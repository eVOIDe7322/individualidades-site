SET local check_function_bodies = off;

CREATE POLICY "access_audit_operator_read" ON "app_private"."access_audit_events"
  FOR SELECT
  TO "access_operator"
  USING (true);

REVOKE ALL ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text) FROM "access_operator";

GRANT EXECUTE ON FUNCTION "app_private"."operator_authorize_email"(text, boolean, text, text, text) TO "access_operator";

REVOKE ALL ON FUNCTION "app_private"."operator_record_invitation_sent"(uuid, text, text, text) FROM "access_operator";

GRANT EXECUTE ON FUNCTION "app_private"."operator_record_invitation_sent"(uuid, text, text, text) TO "access_operator";

REVOKE ALL ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text) FROM "access_operator";

GRANT EXECUTE ON FUNCTION "app_private"."operator_set_system_admin"(uuid, boolean, text, text, text) TO "access_operator";

REVOKE ALL ON SCHEMA "app_private" FROM "access_operator";

GRANT USAGE ON SCHEMA "app_private" TO "access_operator";

REVOKE ALL ON TABLE "app_private"."access_audit_events" FROM "access_operator";

GRANT SELECT ON TABLE "app_private"."access_audit_events" TO "access_operator";
