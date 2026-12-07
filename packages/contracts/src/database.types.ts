
export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {
  
  "public": {
          Tables: {
            "app_config": {
                  Row: {
                    "description": string,"is_public": boolean,"key": string,"updated_at": string,"updated_by": string | null,"value": NonNullable<Json>,"value_type": string
                  }
                  ComputedFields: never
                  Insert: {
                    "description": string,"is_public"?: boolean,"key": string,"updated_at"?: string,"updated_by"?: string | null,"value": NonNullable<Json>,"value_type": string
                  }
                  Update: {
                    "description"?: string,"is_public"?: boolean,"key"?: string,"updated_at"?: string,"updated_by"?: string | null,"value"?: NonNullable<Json>,"value_type"?: string
                  }
                  Relationships: [
                    
                  ]
                },"consents": {
                  Row: {
                    "consent_type": string,"granted_at": string,"id": string,"user_id": string,"version": string,"withdrawn_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "consent_type": string,"granted_at"?: string,"id"?: string,"user_id": string,"version": string,"withdrawn_at"?: string | null
                  }
                  Update: {
                    "consent_type"?: string,"granted_at"?: string,"id"?: string,"user_id"?: string,"version"?: string,"withdrawn_at"?: string | null
                  }
                  Relationships: [
                    
                  ]
                },"feature_flags": {
                  Row: {
                    "description": string,"enabled": boolean,"key": string,"rules": NonNullable<Json>,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "description": string,"enabled"?: boolean,"key": string,"rules"?: NonNullable<Json>,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "description"?: string,"enabled"?: boolean,"key"?: string,"rules"?: NonNullable<Json>,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    
                  ]
                },"platform_roles": {
                  Row: {
                    "created_at": string,"description": string,"key": string,"requires_mfa": boolean
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"description": string,"key": string,"requires_mfa"?: boolean
                  }
                  Update: {
                    "created_at"?: string,"description"?: string,"key"?: string,"requires_mfa"?: boolean
                  }
                  Relationships: [
                    
                  ]
                },"private_spots": {
                  Row: {
                    "client_uuid": string,"created_at": string,"deleted_at": string | null,"id": string,"label": string,"notes": string | null,"owner_id": string,"point": unknown,"public_locality_id": string | null,"updated_at": string,"version": number,"water_type": string
                  }
                  ComputedFields: never
                  Insert: {
                    "client_uuid": string,"created_at"?: string,"deleted_at"?: string | null,"id"?: string,"label": string,"notes"?: string | null,"owner_id"?: string,"point": unknown,"public_locality_id"?: string | null,"updated_at"?: string,"version"?: number,"water_type": string
                  }
                  Update: {
                    "client_uuid"?: string,"created_at"?: string,"deleted_at"?: string | null,"id"?: string,"label"?: string,"notes"?: string | null,"owner_id"?: string,"point"?: unknown,"public_locality_id"?: string | null,"updated_at"?: string,"version"?: number,"water_type"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "private_spots_public_locality_id_fkey"
      columns: ["public_locality_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"profiles": {
                  Row: {
                    "created_at": string,"display_name": string | null,"id": string,"locale": string,"region_id": string | null,"units": string,"updated_at": string,"version": number,"visibility": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"display_name"?: string | null,"id": string,"locale"?: string,"region_id"?: string | null,"units"?: string,"updated_at"?: string,"version"?: number,"visibility"?: string
                  }
                  Update: {
                    "created_at"?: string,"display_name"?: string | null,"id"?: string,"locale"?: string,"region_id"?: string | null,"units"?: string,"updated_at"?: string,"version"?: number,"visibility"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "profiles_region_fk"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"public_place_translations": {
                  Row: {
                    "access_note": string | null,"locale": string,"name": string,"place_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "access_note"?: string | null,"locale": string,"name": string,"place_id": string
                  }
                  Update: {
                    "access_note"?: string | null,"locale"?: string,"name"?: string,"place_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "public_place_translations_place_id_fkey"
      columns: ["place_id"]
isOneToOne: false
      referencedRelation: "public_places"
      referencedColumns: ["id"]
    }
                  ]
                },"public_places": {
                  Row: {
                    "access_status": string,"created_at": string,"id": string,"moderation_state": string,"point": unknown,"region_id": string | null,"slug": string,"source": string,"updated_at": string,"verified_at": string | null,"water_type": string
                  }
                  ComputedFields: never
                  Insert: {
                    "access_status"?: string,"created_at"?: string,"id"?: string,"moderation_state"?: string,"point": unknown,"region_id"?: string | null,"slug": string,"source"?: string,"updated_at"?: string,"verified_at"?: string | null,"water_type": string
                  }
                  Update: {
                    "access_status"?: string,"created_at"?: string,"id"?: string,"moderation_state"?: string,"point"?: unknown,"region_id"?: string | null,"slug"?: string,"source"?: string,"updated_at"?: string,"verified_at"?: string | null,"water_type"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "public_places_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"region_translations": {
                  Row: {
                    "locale": string,"name": string,"region_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "locale": string,"name": string,"region_id": string
                  }
                  Update: {
                    "locale"?: string,"name"?: string,"region_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "region_translations_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"regions": {
                  Row: {
                    "boundary": unknown,"centroid": unknown,"code": string,"created_at": string,"default_locale": string,"enabled": boolean,"id": string,"level": string,"parent_id": string | null,"sort_order": number,"time_zone": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "boundary"?: unknown,"centroid"?: unknown,"code": string,"created_at"?: string,"default_locale"?: string,"enabled"?: boolean,"id"?: string,"level": string,"parent_id"?: string | null,"sort_order"?: number,"time_zone"?: string,"updated_at"?: string
                  }
                  Update: {
                    "boundary"?: unknown,"centroid"?: unknown,"code"?: string,"created_at"?: string,"default_locale"?: string,"enabled"?: boolean,"id"?: string,"level"?: string,"parent_id"?: string | null,"sort_order"?: number,"time_zone"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "regions_parent_id_fkey"
      columns: ["parent_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"role_grants": {
                  Row: {
                    "created_at": string,"expires_at": string | null,"granted_by": string | null,"id": string,"reason": string,"revoke_reason": string | null,"revoked_at": string | null,"revoked_by": string | null,"role": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"expires_at"?: string | null,"granted_by"?: string | null,"id"?: string,"reason": string,"revoke_reason"?: string | null,"revoked_at"?: string | null,"revoked_by"?: string | null,"role": string,"user_id": string
                  }
                  Update: {
                    "created_at"?: string,"expires_at"?: string | null,"granted_by"?: string | null,"id"?: string,"reason"?: string,"revoke_reason"?: string | null,"revoked_at"?: string | null,"revoked_by"?: string | null,"role"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "role_grants_role_fkey"
      columns: ["role"]
isOneToOne: false
      referencedRelation: "platform_roles"
      referencedColumns: ["key"]
    }
                  ]
                },"species": {
                  Row: {
                    "conservation": string,"created_at": string,"habitat": string,"id": string,"origin": string,"release_advised": boolean,"review_state": string,"scientific_name": string,"slug": string,"sort_order": number,"source": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "conservation"?: string,"created_at"?: string,"habitat": string,"id"?: string,"origin"?: string,"release_advised"?: boolean,"review_state"?: string,"scientific_name": string,"slug": string,"sort_order"?: number,"source"?: string,"updated_at"?: string
                  }
                  Update: {
                    "conservation"?: string,"created_at"?: string,"habitat"?: string,"id"?: string,"origin"?: string,"release_advised"?: boolean,"review_state"?: string,"scientific_name"?: string,"slug"?: string,"sort_order"?: number,"source"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    
                  ]
                },"species_aliases": {
                  Row: {
                    "alias": string,"species_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "alias": string,"species_id": string
                  }
                  Update: {
                    "alias"?: string,"species_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "species_aliases_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    }
                  ]
                },"species_regions": {
                  Row: {
                    "region_id": string,"species_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "region_id": string,"species_id": string
                  }
                  Update: {
                    "region_id"?: string,"species_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "species_regions_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "species_regions_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    }
                  ]
                },"species_translations": {
                  Row: {
                    "common_name": string,"description": string | null,"locale": string,"species_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "common_name": string,"description"?: string | null,"locale": string,"species_id": string
                  }
                  Update: {
                    "common_name"?: string,"description"?: string | null,"locale"?: string,"species_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "species_translations_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    }
                  ]
                }
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "delete_private_spot":
{ Args: { "p_id": string }; Returns: undefined
                           },
"get_config":
{ Args: Record<PropertyKey, never>; Returns: {
              "key": string,"value": Json
            }[]
                           },
"get_flags":
{ Args: { "p_app_version"?: string,"p_region_code"?: string }; Returns: {
              "enabled": boolean,"key": string
            }[]
                           },
"get_species":
{ Args: { "p_locale"?: string,"p_slug": string }; Returns: {
              "aliases": (string)[],"common_name": string,"conservation": string,"description": string,"habitat": string,"id": string,"names": Json,"origin": string,"release_advised": boolean,"scientific_name": string,"slug": string
            }[]
                           },
"grant_role":
{ Args: { "p_expires_at"?: string,"p_reason": string,"p_role": string,"p_user": string }; Returns: string
                           },
"list_my_spots":
{ Args: { "p_since"?: string }; Returns: {
              "client_uuid": string,"deleted": boolean,"id": string,"label": string,"lat": number,"lng": number,"notes": string,"public_locality_id": string,"updated_at": string,"version": number,"water_type": string
            }[]
                           },
"list_public_places":
{ Args: { "p_locale"?: string,"p_water_type"?: string }; Returns: {
              "access_note": string,"access_status": string,"district_code": string,"district_name": string,"id": string,"lat": number,"lng": number,"name": string,"slug": string,"water_type": string
            }[]
                           },
"list_regions":
{ Args: { "p_locale"?: string }; Returns: {
              "code": string,"id": string,"level": string,"name": string,"parent_id": string,"sort_order": number,"time_zone": string
            }[]
                           },
"list_species":
{ Args: { "p_habitat"?: string,"p_locale"?: string,"p_query"?: string,"p_region_code"?: string }; Returns: {
              "common_name": string,"conservation": string,"habitat": string,"id": string,"malayalam_name": string,"origin": string,"release_advised": boolean,"scientific_name": string,"slug": string
            }[]
                           },
"record_consent":
{ Args: { "p_type": string,"p_version": string }; Returns: {
              "consent_type": string,
"granted_at": string,
"id": string,
"user_id": string,
"version": string,
"withdrawn_at": string | null
            }
                          SetofOptions: {
        from: "*"
        to: "consents"
        isOneToOne: true
        isSetofReturn: false
      } },
"revoke_role":
{ Args: { "p_reason": string,"p_role": string,"p_user": string }; Returns: undefined
                           },
"save_private_spot":
{ Args: { "p_base_version"?: number,"p_client_uuid": string,"p_label": string,"p_lat": number,"p_lng": number,"p_notes"?: string,"p_water_type": string }; Returns: {
              "id": string,"public_locality_id": string,"version": number
            }[]
                           },
"set_config_value":
{ Args: { "p_key": string,"p_reason": string,"p_value": Json }; Returns: undefined
                           },
"set_flag":
{ Args: { "p_description"?: string,"p_enabled": boolean,"p_key": string,"p_reason": string,"p_rules": Json }; Returns: undefined
                           },
"set_place_state":
{ Args: { "p_reason": string,"p_slug": string,"p_state": string }; Returns: undefined
                           },
"set_species_name":
{ Args: { "p_common_name": string,"p_description"?: string,"p_locale": string,"p_reason": string,"p_slug": string }; Returns: undefined
                           },
"set_species_review_state":
{ Args: { "p_reason": string,"p_slug": string,"p_state": string }; Returns: undefined
                           },
"withdraw_consent":
{ Args: { "p_type": string }; Returns: undefined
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
  "public": {
          Enums: {
            
          }
        }
} as const
