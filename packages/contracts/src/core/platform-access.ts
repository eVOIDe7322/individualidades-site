import { z } from "zod";

export const platformAccessEntrySchema = z.object({
  email: z.string().email(),
  accessStatus: z.enum(["ACTIVE", "DISABLED", "PENDING", "REVOKED"]),
  invitationStatus: z.enum(["NONE", "SENT", "CONFIRMED", "UNCONFIRMED"]),
  authorizedAt: z.string().datetime({ offset: true }),
}).strict();

export const platformAccessListSchema = z.array(platformAccessEntrySchema);
export type PlatformAccessEntry = z.infer<typeof platformAccessEntrySchema>;
