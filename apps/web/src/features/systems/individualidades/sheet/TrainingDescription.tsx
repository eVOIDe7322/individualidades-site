import type { IndividualidadesEditableSheet } from "@individualidades/contracts/systems/individualidades";
import { DescriptionText } from "./DescriptionText";
import styles from "./EditableSheet.module.css";

export function TrainingDescription({ instanceId, content }: { instanceId: string; content: IndividualidadesEditableSheet["content"] }) {
  const definition = content.find(item => item.instance_id === instanceId && item.content_type === "training")?.definition;
  return definition ? <p className={styles["trainingDescription"]}><DescriptionText>{definition.description}</DescriptionText></p> : null;
}
