// GENERATED FILE — DO NOT EDIT MANUALLY.


export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {
  
  "graphql_public": {
          Tables: {
            [_ in never]: never
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "graphql":
{ Args: { "extensions"?: Json,"operationName"?: string,"query"?: string,"variables"?: Json }; Returns: Json
                           }
          }
          Enums: {
            [_ in never]: never
          }
          CompositeTypes: {
            [_ in never]: never
          }
        },"public": {
          Tables: {
            [_ in never]: never
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "admin_list_authorized_emails":
{ Args: Record<PropertyKey, never>; Returns: {
              "authorization_active": boolean,"authorized_at": string,"email": string,"has_active_account": boolean,"has_disabled_account": boolean
            }[]
                           },
"admin_record_invitation_sent":
{ Args: { "allowlist_id": string,"reason": string }; Returns: undefined
                           },
"admin_set_account_state":
{ Args: { "reason": string,"state": string,"target_user_id": string }; Returns: undefined
                           },
"admin_set_email_authorization":
{ Args: { "allowed": boolean,"email": string,"reason": string }; Returns: string
                           },
"create_individualidades_content":
{ Args: { "command_id": string,"content_type": string,"definition": Json,"sheet_id": string }; Returns: Json
                           },
"create_sheet_from_template":
{ Args: { "command_id": string,"name": string,"template_version_id": string }; Returns: Json
                           },
"create_template":
{ Args: { "author_email": string,"command_id": string,"template_name": string }; Returns: Json
                           },
"create_template_draft":
{ Args: { "command_id": string,"source_version_id": string,"template_id": string }; Returns: Json
                           },
"current_user_access":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"current_user_is_system_admin":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"list_available_templates":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"list_individualidades_official_abilities":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"list_managed_templates":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"list_my_sheets":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"list_sheet_members":
{ Args: { "target_sheet": string }; Returns: Json
                           },
"list_template_author_recovery_candidates":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"list_template_grants":
{ Args: { "template_id": string }; Returns: Json
                           },
"list_template_versions":
{ Args: { "template_id": string }; Returns: Json
                           },
"manage_sheet_member":
{ Args: { "operation": string,"target_email": string,"target_role": string,"target_sheet": string,"target_user_id": string }; Returns: undefined
                           },
"manage_template_grant":
{ Args: { "operation": string,"reason": string,"target_email": string,"target_user_id": string,"template_id": string }; Returns: Json
                           },
"publish_individualidades_official_ability":
{ Args: { "command_id": string,"content_id": string,"definition": Json,"expected_version": number }; Returns: Json
                           },
"publish_template_draft":
{ Args: { "template_id": string,"version_id": string }; Returns: Json
                           },
"publish_template_revision":
{ Args: { "expected_revision": string,"template_id": string,"version_id": string }; Returns: Json
                           },
"read_individualidades_catalog":
{ Args: { "sheet_id": string }; Returns: Json
                           },
"read_individualidades_initial_sheet":
{ Args: { "sheet_id": string }; Returns: Json
                           },
"read_individualidades_sheet":
{ Args: { "sheet_id": string }; Returns: Json
                           },
"read_individualidades_template_catalog":
{ Args: { "template_id": string }; Returns: Json
                           },
"read_individualidades_template_preview":
{ Args: { "version_id": string }; Returns: Json
                           },
"read_sheet":
{ Args: { "sheet_id": string }; Returns: Json
                           },
"read_sheet_history":
{ Args: { "sheet_id": string }; Returns: Json
                           },
"recover_template_author":
{ Args: { "reason": string,"target_email": string,"template_id": string }; Returns: undefined
                           },
"retire_template_version":
{ Args: { "template_id": string,"version_id": string }; Returns: undefined
                           },
"save_individualidades_sheet":
{ Args: { "changes": Json,"command_id": string,"expected_revision": number,"sheet_id": string }; Returns: Json
                           },
"set_current_template_version":
{ Args: { "template_id": string,"version_id": string }; Returns: undefined
                           },
"template_authoring":
{ Args: { "command_id"?: string,"definition"?: Json,"expected_revision"?: string,"operation": string,"source_revision"?: string,"template_id": string,"version_id": string }; Returns: Json
                           }
          }
          Enums: {
            [_ in never]: never
          }
          CompositeTypes: {
            [_ in never]: never
          }
        }
}

type DatabaseWithoutInternals = Omit<Database, '__InternalSupabase'>

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
  ? (DefaultSchema["Tables"] & DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
      Row: infer R
    }
    ? R
    : never
  : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
  ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Insert: infer I
    }
    ? I
    : never
  : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
  ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Update: infer U
    }
    ? U
    : never
  : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never
> = DefaultSchemaEnumNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
  ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
  : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never
> = PublicCompositeTypeNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
  ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
  : never

export const Constants = {
  "graphql_public": {
          Enums: {
            
          }
        },"public": {
          Enums: {
            
          }
        }
} as const
