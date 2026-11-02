import assert from "node:assert/strict";
import { fixtureSql } from "./rq005-local-fixture.mjs";

const sql = value => `'${String(value).replaceAll("'", "''")}'`;

export async function testSheetMembers({ owner, member, parallelMember, sheetId, systemAdmin }) {
  const list = async (client, targetSheet = sheetId) => client.rpc("list_sheet_members", { target_sheet: targetSheet });
  const change = async (client, operation, email, userId, role, targetSheet = sheetId) => client.rpc("manage_sheet_member", {
    target_sheet: targetSheet,
    operation,
    target_email: email,
    target_user_id: userId,
    target_role: role,
  });
  const denied = async response => assert.equal(response.error?.code, "42501", "only the Sheet Owner manages membership");

  const initial = await list(owner.client);
  assert.ifError(initial.error);
  assert.deepEqual(initial.data.map(item => [item.userId, item.role]), [[owner.id, "OWNER"]]);
  await denied(await change(owner.client, "UPSERT", owner.email, null, "VIEWER"));
  const removeSelf = await change(owner.client, "REMOVE", null, owner.id, null);
  assert.ok(["42501", "22023"].includes(removeSelf.error?.code), "Owner cannot remove their own membership");
  assert.deepEqual((await list(owner.client)).data.map(item => [item.userId, item.role]), [[owner.id, "OWNER"]], "Owner membership cannot be changed or removed");
  const unavailableSheetId = "90000000-0000-4000-8000-000000000022";
  await denied(await list(owner.client, unavailableSheetId));
  await denied(await change(owner.client, "UPSERT", member.email, null, "EDITOR", unavailableSheetId));
  if (systemAdmin) {
    assert.equal((await list(systemAdmin.client)).error?.code, "42501", "System Admin without membership is not a Sheet Owner");
    await denied(await change(systemAdmin.client, "UPSERT", member.email, null, "EDITOR"));
  }
  await denied(await list(member.client));
  await denied(await change(member.client, "UPSERT", owner.email, null, "VIEWER"));

  const added = await change(owner.client, "UPSERT", member.email, null, "EDITOR");
  assert.ifError(added.error);
  let members = await list(owner.client);
  assert.ifError(members.error);
  assert.ok(members.data.some(item => item.userId === member.id && item.role === "EDITOR"));
  let readable = await member.client.rpc("read_sheet", { sheet_id: sheetId });
  assert.ifError(readable.error);
  assert.equal(readable.data.memberRole, "EDITOR");
  await denied(await list(member.client));
  await denied(await change(member.client, "UPSERT", owner.email, null, "VIEWER"));

  const downgraded = await change(owner.client, "UPSERT", member.email, null, "VIEWER");
  assert.ifError(downgraded.error);
  members = await list(owner.client);
  assert.ifError(members.error);
  assert.ok(members.data.some(item => item.userId === member.id && item.role === "VIEWER"));
  readable = await member.client.rpc("read_sheet", { sheet_id: sheetId });
  assert.ifError(readable.error);
  assert.equal(readable.data.memberRole, "VIEWER");
  await denied(await list(member.client));
  await denied(await change(member.client, "REMOVE", null, owner.id, null));

  const removed = await change(owner.client, "REMOVE", null, member.id, null);
  assert.ifError(removed.error);
  members = await list(owner.client);
  assert.ifError(members.error);
  assert.deepEqual(members.data.map(item => [item.userId, item.role]), [[owner.id, "OWNER"]]);
  assert.equal((await member.client.rpc("read_sheet", { sheet_id: sheetId })).error?.code, "42501");

  const concurrentAdds = await Promise.all([
    change(owner.client, "UPSERT", member.email, null, "EDITOR"),
    change(owner.client, "UPSERT", parallelMember.email, null, "VIEWER"),
  ]);
  for (const result of concurrentAdds) assert.ifError(result.error);
  members = await list(owner.client);
  assert.ifError(members.error);
  assert.equal(members.data.filter(item => [member.id, parallelMember.id].includes(item.userId)).length, 2, "concurrent adds preserve both distinct members");
  const concurrentRoles = await Promise.all([
    change(owner.client, "UPSERT", member.email, null, "EDITOR"),
    change(owner.client, "UPSERT", member.email, null, "VIEWER"),
  ]);
  for (const result of concurrentRoles) assert.ifError(result.error);
  members = await list(owner.client);
  assert.ifError(members.error);
  assert.equal(members.data.filter(item => item.userId === member.id).length, 1, "concurrent role changes preserve a single membership row");
  assert.ok(["EDITOR", "VIEWER"].includes(members.data.find(item => item.userId === member.id)?.role));
  const concurrentRemovals = await Promise.all([
    change(owner.client, "REMOVE", null, member.id, null),
    change(owner.client, "REMOVE", null, parallelMember.id, null),
  ]);
  for (const result of concurrentRemovals) assert.ifError(result.error);
  assert.deepEqual((await list(owner.client)).data.map(item => [item.userId, item.role]), [[owner.id, "OWNER"]]);

  const addForRevocation = await change(owner.client, "UPSERT", parallelMember.email, null, "VIEWER");
  assert.ifError(addForRevocation.error);
  assert.ifError((await parallelMember.client.rpc("read_sheet", { sheet_id: sheetId })).error);
  fixtureSql(`select app_private.operator_authorize_email(${sql(parallelMember.email)},false,'RQ022 local fixture','individualidades-site',${sql(`REVOKE ${parallelMember.email}`)});`);
  const readdRevoked = await change(owner.client, "UPSERT", parallelMember.email, null, "EDITOR");
  await denied(readdRevoked);
  const revokedAccess = await parallelMember.client.rpc("current_user_access");
  assert.ifError(revokedAccess.error);
  assert.equal(revokedAccess.data, false, "an old session loses access when its email leaves the allowlist");
  assert.equal((await parallelMember.client.rpc("read_sheet", { sheet_id: sheetId })).error?.code, "42501");
  const removeRevoked = await change(owner.client, "REMOVE", null, parallelMember.id, null);
  assert.ifError(removeRevoked.error);
  assert.deepEqual((await list(owner.client)).data.map(item => [item.userId, item.role]), [[owner.id, "OWNER"]]);

  return true;
}
