import { existsSync, lstatSync, mkdirSync, realpathSync, rmSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { spawnSync } from "node:child_process";
import { setTimeout as delay } from "node:timers/promises";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
if (process.env.DOCKER_HOST && !/^(?:npipe|unix):/.test(process.env.DOCKER_HOST)) {
  throw new Error("Only a local Docker socket is allowed for this probe.");
}
function docker(args, tolerateFailure = false) {
  const result = spawnSync("docker", args, { encoding: "utf8", cwd: root });
  if (result.error) throw result.error;
  if (result.status !== 0 && !tolerateFailure) throw new Error((result.stderr || result.stdout).trim());
  return result;
}

const endpoint = process.env.DOCKER_HOST || docker(["context", "inspect", "--format", "{{.Endpoints.docker.Host}}"]).stdout.trim();
if (!/^(?:npipe|unix):/.test(endpoint)) throw new Error("The Docker context must use a local socket.");
const image = docker(["inspect", "--format", "{{.Config.Image}}", "supabase_edge_runtime_individualidades-site"]).stdout.trim();
if (!/^public\.ecr\.aws\/supabase\/edge-runtime:|^supabase\/edge-runtime:/.test(image)) throw new Error("Unexpected Edge Runtime image: " + image);
const directory = path.join(root, "tmp", "rq004-edge-imports");
mkdirSync(directory, { recursive: true });
const relative = path.relative(path.join(root, "tmp"), realpathSync(directory));
if (relative.startsWith("..") || path.isAbsolute(relative) || lstatSync(directory).isSymbolicLink()) throw new Error("Unsafe probe directory");
const bundle = path.join(directory, "probe.eszip");
if (existsSync(bundle)) throw new Error("A prior probe artifact exists; review it before running again.");
const zod = realpathSync(path.join(root, "packages/contracts/node_modules/zod"));
const mount = (source, target, readonly = true) => ["--mount", `type=bind,source=${source},target=${target}${readonly ? ",readonly" : ""}`];
const sources = [
  ...mount(path.join(root, "packages"), "/workspace/packages"),
  ...["index.ts", "deno.json"].flatMap((file) => mount(path.join(root, "tests/edge/imports", file), "/workspace/" + file)),
  ...mount(zod, "/workspace/vendor/zod"),
];
let container;
try {
  docker(["run", "--rm", "--pull=never", "--network=none", "--workdir", "/workspace",
    ...sources, ...mount(directory, "/artifact", false), image,
    "bundle", "--entrypoint", "/workspace/index.ts", "--output", "/artifact/probe.eszip",
  ]);
  container = docker(["run", "-d", "--pull=never", "--network=none",
    ...mount(directory, "/artifact"), image, "start", "--main-service", "/artifact/probe.eszip",
  ]).stdout.trim();
  if (!/^[a-f0-9]{64}$/.test(container)) throw new Error("Invalid container ID");
  const deadline = Date.now() + 20_000;
  let logs = "";
  let passed = false;
  while (Date.now() < deadline) {
    const result = docker(["logs", container], true);
    logs = result.stdout + result.stderr;
    const match = logs.match(/RQ004_IMPORT_PROBE_PASS (\{[^\n]+\})/);
    if (match) {
      const evidence = JSON.parse(match[1]);
      if (!evidence.coreValid || !evidence.wrongSystemRejected || !evidence.rpgFieldRejected
        || !evidence.initialStateValid || !evidence.xpProgressionValid || !evidence.forgedOwnerRejected) throw new Error("Invalid proof result");
      console.log(JSON.stringify({ runtimeImage: image, ...evidence, network: "none", publishedPorts: 0 }));
      passed = true;
      break;
    }
    await delay(250);
  }
  if (!passed) throw new Error("Edge Runtime import proof failed: " + logs.slice(-3000));
} finally {
  if (container && /^[a-f0-9]{64}$/.test(container)) {
    docker(["stop", "--time", "2", container], true);
    docker(["rm", container]);
  }
  if (existsSync(bundle) && !lstatSync(bundle).isSymbolicLink()) rmSync(bundle);
}
