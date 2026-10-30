import { DescriptionText } from "./DescriptionText";
import { officialAbilityFields } from "./officialAbilityFields";

export function AbilityDetails({ definition }: { definition?: { requirements?: string; details: Record<string,string | undefined> } | undefined }) {
  if (!definition) return null;
  return <>
    {definition.requirements && <p><strong>Requisitos:</strong> <DescriptionText>{definition.requirements}</DescriptionText></p>}
    {officialAbilityFields.map(([key,label]) => definition.details[key] ? <p key={key}><strong>{label}:</strong> <DescriptionText>{definition.details[key]}</DescriptionText></p> : null)}
  </>;
}
