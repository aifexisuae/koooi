
export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {
  
  "public": {
          Tables: {
            "advisories": {
                  Row: {
                    "created_at": string,"created_by": string | null,"ends_at": string,"id": string,"region_id": string,"severity": string,"starts_at": string,"withdrawn_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"ends_at": string,"id"?: string,"region_id": string,"severity": string,"starts_at"?: string,"withdrawn_at"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"ends_at"?: string,"id"?: string,"region_id"?: string,"severity"?: string,"starts_at"?: string,"withdrawn_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "advisories_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"advisory_translations": {
                  Row: {
                    "advisory_id": string,"body": string | null,"locale": string,"title": string
                  }
                  ComputedFields: never
                  Insert: {
                    "advisory_id": string,"body"?: string | null,"locale": string,"title": string
                  }
                  Update: {
                    "advisory_id"?: string,"body"?: string | null,"locale"?: string,"title"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "advisory_translations_advisory_id_fkey"
      columns: ["advisory_id"]
isOneToOne: false
      referencedRelation: "advisories"
      referencedColumns: ["id"]
    }
                  ]
                },"ai_budgets": {
                  Row: {
                    "limit_minor": number,"period": string,"provider_key": string
                  }
                  ComputedFields: never
                  Insert: {
                    "limit_minor": number,"period": string,"provider_key": string
                  }
                  Update: {
                    "limit_minor"?: number,"period"?: string,"provider_key"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "ai_budgets_provider_key_fkey"
      columns: ["provider_key"]
isOneToOne: false
      referencedRelation: "ai_providers"
      referencedColumns: ["key"]
    }
                  ]
                },"ai_providers": {
                  Row: {
                    "capability": string,"cost_per_call_minor": number,"currency": string,"display_name": string,"enabled": boolean,"key": string,"model": string,"priority": number,"region_codes": (string)[],"timeout_ms": number,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "capability": string,"cost_per_call_minor"?: number,"currency"?: string,"display_name": string,"enabled"?: boolean,"key": string,"model": string,"priority"?: number,"region_codes"?: (string)[],"timeout_ms"?: number,"updated_at"?: string
                  }
                  Update: {
                    "capability"?: string,"cost_per_call_minor"?: number,"currency"?: string,"display_name"?: string,"enabled"?: boolean,"key"?: string,"model"?: string,"priority"?: number,"region_codes"?: (string)[],"timeout_ms"?: number,"updated_at"?: string
                  }
                  Relationships: [
                    
                  ]
                },"app_config": {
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
                },"appeals": {
                  Row: {
                    "action_id": string,"appellant_id": string,"body": string,"created_at": string,"decided_at": string | null,"decision_note": string | null,"id": string,"reviewer_id": string | null,"state": string
                  }
                  ComputedFields: never
                  Insert: {
                    "action_id": string,"appellant_id": string,"body": string,"created_at"?: string,"decided_at"?: string | null,"decision_note"?: string | null,"id"?: string,"reviewer_id"?: string | null,"state"?: string
                  }
                  Update: {
                    "action_id"?: string,"appellant_id"?: string,"body"?: string,"created_at"?: string,"decided_at"?: string | null,"decision_note"?: string | null,"id"?: string,"reviewer_id"?: string | null,"state"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "appeals_action_id_fkey"
      columns: ["action_id"]
isOneToOne: true
      referencedRelation: "moderation_actions"
      referencedColumns: ["id"]
    }
                  ]
                },"article_translations": {
                  Row: {
                    "article_id": string,"body": string,"locale": string,"summary": string | null,"title": string
                  }
                  ComputedFields: never
                  Insert: {
                    "article_id": string,"body": string,"locale": string,"summary"?: string | null,"title": string
                  }
                  Update: {
                    "article_id"?: string,"body"?: string,"locale"?: string,"summary"?: string | null,"title"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "article_translations_article_id_fkey"
      columns: ["article_id"]
isOneToOne: false
      referencedRelation: "articles"
      referencedColumns: ["id"]
    }
                  ]
                },"articles": {
                  Row: {
                    "created_at": string,"edited_by": string | null,"id": string,"published_at": string | null,"published_by": string | null,"slug": string,"state": string,"topic": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"edited_by"?: string | null,"id"?: string,"published_at"?: string | null,"published_by"?: string | null,"slug": string,"state"?: string,"topic"?: string,"updated_at"?: string
                  }
                  Update: {
                    "created_at"?: string,"edited_by"?: string | null,"id"?: string,"published_at"?: string | null,"published_by"?: string | null,"slug"?: string,"state"?: string,"topic"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    
                  ]
                },"blocks": {
                  Row: {
                    "blocked_id": string,"blocker_id": string,"created_at": string,"id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "blocked_id": string,"blocker_id": string,"created_at"?: string,"id"?: string
                  }
                  Update: {
                    "blocked_id"?: string,"blocker_id"?: string,"created_at"?: string,"id"?: string
                  }
                  Relationships: [
                    
                  ]
                },"catch_media": {
                  Row: {
                    "byte_size": number | null,"catch_id": string,"checksum": string | null,"client_uuid": string,"created_at": string,"id": string,"mime_type": string,"object_path": string,"owner_id": string,"updated_at": string,"upload_state": string
                  }
                  ComputedFields: never
                  Insert: {
                    "byte_size"?: number | null,"catch_id": string,"checksum"?: string | null,"client_uuid": string,"created_at"?: string,"id"?: string,"mime_type": string,"object_path": string,"owner_id"?: string,"updated_at"?: string,"upload_state"?: string
                  }
                  Update: {
                    "byte_size"?: number | null,"catch_id"?: string,"checksum"?: string | null,"client_uuid"?: string,"created_at"?: string,"id"?: string,"mime_type"?: string,"object_path"?: string,"owner_id"?: string,"updated_at"?: string,"upload_state"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "catch_media_catch_id_fkey"
      columns: ["catch_id"]
isOneToOne: false
      referencedRelation: "catches"
      referencedColumns: ["id"]
    }
                  ]
                },"catch_shares": {
                  Row: {
                    "catch_id": string,"created_at": string,"id": string,"owner_id": string,"revoked_at": string | null,"token": string
                  }
                  ComputedFields: never
                  Insert: {
                    "catch_id": string,"created_at"?: string,"id"?: string,"owner_id": string,"revoked_at"?: string | null,"token": string
                  }
                  Update: {
                    "catch_id"?: string,"created_at"?: string,"id"?: string,"owner_id"?: string,"revoked_at"?: string | null,"token"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "catch_shares_catch_id_fkey"
      columns: ["catch_id"]
isOneToOne: false
      referencedRelation: "catches"
      referencedColumns: ["id"]
    }
                  ]
                },"catches": {
                  Row: {
                    "air_temp_c": number | null,"bait": string | null,"caught_at": string,"client_uuid": string,"created_at": string,"deleted_at": string | null,"depth_m": number | null,"hook_size": string | null,"id": string,"length_mm": number | null,"owner_id": string,"private_point": unknown,"public_locality_id": string | null,"released": boolean,"species_id": string | null,"species_note": string | null,"spot_id": string | null,"story": string | null,"technique": string | null,"tide_state": string | null,"trip_id": string | null,"updated_at": string,"version": number,"water_temp_c": number | null,"water_type": string | null,"wave_m": number | null,"weather_code": number | null,"weight_g": number | null,"wind_dir_deg": number | null,"wind_kmh": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "air_temp_c"?: number | null,"bait"?: string | null,"caught_at": string,"client_uuid": string,"created_at"?: string,"deleted_at"?: string | null,"depth_m"?: number | null,"hook_size"?: string | null,"id"?: string,"length_mm"?: number | null,"owner_id"?: string,"private_point"?: unknown,"public_locality_id"?: string | null,"released"?: boolean,"species_id"?: string | null,"species_note"?: string | null,"spot_id"?: string | null,"story"?: string | null,"technique"?: string | null,"tide_state"?: string | null,"trip_id"?: string | null,"updated_at"?: string,"version"?: number,"water_temp_c"?: number | null,"water_type"?: string | null,"wave_m"?: number | null,"weather_code"?: number | null,"weight_g"?: number | null,"wind_dir_deg"?: number | null,"wind_kmh"?: number | null
                  }
                  Update: {
                    "air_temp_c"?: number | null,"bait"?: string | null,"caught_at"?: string,"client_uuid"?: string,"created_at"?: string,"deleted_at"?: string | null,"depth_m"?: number | null,"hook_size"?: string | null,"id"?: string,"length_mm"?: number | null,"owner_id"?: string,"private_point"?: unknown,"public_locality_id"?: string | null,"released"?: boolean,"species_id"?: string | null,"species_note"?: string | null,"spot_id"?: string | null,"story"?: string | null,"technique"?: string | null,"tide_state"?: string | null,"trip_id"?: string | null,"updated_at"?: string,"version"?: number,"water_temp_c"?: number | null,"water_type"?: string | null,"wave_m"?: number | null,"weather_code"?: number | null,"weight_g"?: number | null,"wind_dir_deg"?: number | null,"wind_kmh"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "catches_public_locality_id_fkey"
      columns: ["public_locality_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "catches_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "catches_spot_id_fkey"
      columns: ["spot_id"]
isOneToOne: false
      referencedRelation: "private_spots"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "catches_trip_id_fkey"
      columns: ["trip_id"]
isOneToOne: false
      referencedRelation: "trips"
      referencedColumns: ["id"]
    }
                  ]
                },"checklist_sessions": {
                  Row: {
                    "completed_at": string | null,"created_at": string,"id": string,"items": NonNullable<Json>,"template_id": string | null,"template_name": string,"trip_note": string | null,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "completed_at"?: string | null,"created_at"?: string,"id"?: string,"items": NonNullable<Json>,"template_id"?: string | null,"template_name": string,"trip_note"?: string | null,"user_id": string
                  }
                  Update: {
                    "completed_at"?: string | null,"created_at"?: string,"id"?: string,"items"?: NonNullable<Json>,"template_id"?: string | null,"template_name"?: string,"trip_note"?: string | null,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "checklist_sessions_template_id_fkey"
      columns: ["template_id"]
isOneToOne: false
      referencedRelation: "checklist_templates"
      referencedColumns: ["id"]
    }
                  ]
                },"checklist_templates": {
                  Row: {
                    "created_at": string,"fishing_type": string,"id": string,"items": NonNullable<Json>,"name": string,"name_ar": string | null,"name_hi": string | null,"name_ml": string | null,"sort_order": number,"updated_at": string,"user_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"fishing_type"?: string,"id"?: string,"items": NonNullable<Json>,"name": string,"name_ar"?: string | null,"name_hi"?: string | null,"name_ml"?: string | null,"sort_order"?: number,"updated_at"?: string,"user_id"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"fishing_type"?: string,"id"?: string,"items"?: NonNullable<Json>,"name"?: string,"name_ar"?: string | null,"name_hi"?: string | null,"name_ml"?: string | null,"sort_order"?: number,"updated_at"?: string,"user_id"?: string | null
                  }
                  Relationships: [
                    
                  ]
                },"club_invites": {
                  Row: {
                    "club_id": string,"code_hash": string,"created_at": string,"created_by": string | null,"expires_at": string,"id": string,"used_at": string | null,"used_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "club_id": string,"code_hash": string,"created_at"?: string,"created_by"?: string | null,"expires_at"?: string,"id"?: string,"used_at"?: string | null,"used_by"?: string | null
                  }
                  Update: {
                    "club_id"?: string,"code_hash"?: string,"created_at"?: string,"created_by"?: string | null,"expires_at"?: string,"id"?: string,"used_at"?: string | null,"used_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "club_invites_club_id_fkey"
      columns: ["club_id"]
isOneToOne: false
      referencedRelation: "clubs"
      referencedColumns: ["id"]
    }
                  ]
                },"club_members": {
                  Row: {
                    "club_id": string,"joined_at": string,"role": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "club_id": string,"joined_at"?: string,"role": string,"user_id": string
                  }
                  Update: {
                    "club_id"?: string,"joined_at"?: string,"role"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "club_members_club_id_fkey"
      columns: ["club_id"]
isOneToOne: false
      referencedRelation: "clubs"
      referencedColumns: ["id"]
    }
                  ]
                },"clubs": {
                  Row: {
                    "about": string | null,"contact": string | null,"created_at": string,"created_by": string | null,"evidence_note": string | null,"id": string,"name": string,"region_id": string,"slug": string,"state": string,"state_reason": string | null,"updated_at": string,"verified_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "about"?: string | null,"contact"?: string | null,"created_at"?: string,"created_by"?: string | null,"evidence_note"?: string | null,"id"?: string,"name": string,"region_id": string,"slug": string,"state"?: string,"state_reason"?: string | null,"updated_at"?: string,"verified_at"?: string | null
                  }
                  Update: {
                    "about"?: string | null,"contact"?: string | null,"created_at"?: string,"created_by"?: string | null,"evidence_note"?: string | null,"id"?: string,"name"?: string,"region_id"?: string,"slug"?: string,"state"?: string,"state_reason"?: string | null,"updated_at"?: string,"verified_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "clubs_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
                  ]
                },"conditions_cache": {
                  Row: {
                    "cell": string,"fetched_at": string,"payload": NonNullable<Json>
                  }
                  ComputedFields: never
                  Insert: {
                    "cell": string,"fetched_at"?: string,"payload": NonNullable<Json>
                  }
                  Update: {
                    "cell"?: string,"fetched_at"?: string,"payload"?: NonNullable<Json>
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
                },"device_tokens": {
                  Row: {
                    "created_at": string,"id": string,"platform": string,"token": string,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"id"?: string,"platform": string,"token": string,"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "created_at"?: string,"id"?: string,"platform"?: string,"token"?: string,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    
                  ]
                },"event_entries": {
                  Row: {
                    "catch_id": string,"caught_at": string,"edited_at": string | null,"event_id": string,"flag_duplicate": boolean,"flag_late_log": boolean,"flag_outside": boolean,"id": string,"length_mm": number | null,"review_reason": string | null,"review_state": string,"reviewed_at": string | null,"reviewed_by": string | null,"species_id": string | null,"submitted_at": string,"user_id": string,"weight_g": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "catch_id": string,"caught_at": string,"edited_at"?: string | null,"event_id": string,"flag_duplicate"?: boolean,"flag_late_log"?: boolean,"flag_outside"?: boolean,"id"?: string,"length_mm"?: number | null,"review_reason"?: string | null,"review_state"?: string,"reviewed_at"?: string | null,"reviewed_by"?: string | null,"species_id"?: string | null,"submitted_at"?: string,"user_id": string,"weight_g"?: number | null
                  }
                  Update: {
                    "catch_id"?: string,"caught_at"?: string,"edited_at"?: string | null,"event_id"?: string,"flag_duplicate"?: boolean,"flag_late_log"?: boolean,"flag_outside"?: boolean,"id"?: string,"length_mm"?: number | null,"review_reason"?: string | null,"review_state"?: string,"reviewed_at"?: string | null,"reviewed_by"?: string | null,"species_id"?: string | null,"submitted_at"?: string,"user_id"?: string,"weight_g"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "event_entries_catch_id_fkey"
      columns: ["catch_id"]
isOneToOne: false
      referencedRelation: "catches"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "event_entries_event_id_fkey"
      columns: ["event_id"]
isOneToOne: false
      referencedRelation: "events"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "event_entries_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    }
                  ]
                },"event_registrations": {
                  Row: {
                    "event_id": string,"registered_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "event_id": string,"registered_at"?: string,"user_id": string
                  }
                  Update: {
                    "event_id"?: string,"registered_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "event_registrations_event_id_fkey"
      columns: ["event_id"]
isOneToOne: false
      referencedRelation: "events"
      referencedColumns: ["id"]
    }
                  ]
                },"event_results": {
                  Row: {
                    "catches": number,"display_name": string | null,"event_id": string,"rank": number,"score": number,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "catches": number,"display_name"?: string | null,"event_id": string,"rank": number,"score": number,"user_id": string
                  }
                  Update: {
                    "catches"?: number,"display_name"?: string | null,"event_id"?: string,"rank"?: number,"score"?: number,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "event_results_event_id_fkey"
      columns: ["event_id"]
isOneToOne: false
      referencedRelation: "events"
      referencedColumns: ["id"]
    }
                  ]
                },"event_translations": {
                  Row: {
                    "event_id": string,"locale": string,"rules": string | null,"title": string
                  }
                  ComputedFields: never
                  Insert: {
                    "event_id": string,"locale": string,"rules"?: string | null,"title": string
                  }
                  Update: {
                    "event_id"?: string,"locale"?: string,"rules"?: string | null,"title"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "event_translations_event_id_fkey"
      columns: ["event_id"]
isOneToOne: false
      referencedRelation: "events"
      referencedColumns: ["id"]
    }
                  ]
                },"events": {
                  Row: {
                    "club_id": string,"created_at": string,"created_by": string | null,"ends_at": string,"id": string,"max_entries": number,"members_only": boolean,"published_at": string | null,"region_id": string,"results_at": string | null,"scoring": string,"species_ids": (string)[],"sponsor_name": string | null,"sponsored": boolean,"starts_at": string,"state": string,"updated_at": string,"water_types": (string)[]
                  }
                  ComputedFields: never
                  Insert: {
                    "club_id": string,"created_at"?: string,"created_by"?: string | null,"ends_at": string,"id"?: string,"max_entries"?: number,"members_only"?: boolean,"published_at"?: string | null,"region_id": string,"results_at"?: string | null,"scoring"?: string,"species_ids"?: (string)[],"sponsor_name"?: string | null,"sponsored"?: boolean,"starts_at": string,"state"?: string,"updated_at"?: string,"water_types"?: (string)[]
                  }
                  Update: {
                    "club_id"?: string,"created_at"?: string,"created_by"?: string | null,"ends_at"?: string,"id"?: string,"max_entries"?: number,"members_only"?: boolean,"published_at"?: string | null,"region_id"?: string,"results_at"?: string | null,"scoring"?: string,"species_ids"?: (string)[],"sponsor_name"?: string | null,"sponsored"?: boolean,"starts_at"?: string,"state"?: string,"updated_at"?: string,"water_types"?: (string)[]
                  }
                  Relationships: [
                    {
      foreignKeyName: "events_club_id_fkey"
      columns: ["club_id"]
isOneToOne: false
      referencedRelation: "clubs"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "events_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    }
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
                },"fishing_group_invites": {
                  Row: {
                    "code_hash": string,"created_at": string,"created_by": string | null,"expires_at": string,"group_id": string,"id": string,"max_uses": number,"member_id": string | null,"revoked_at": string | null,"uses": number
                  }
                  ComputedFields: never
                  Insert: {
                    "code_hash": string,"created_at"?: string,"created_by"?: string | null,"expires_at"?: string,"group_id": string,"id"?: string,"max_uses": number,"member_id"?: string | null,"revoked_at"?: string | null,"uses"?: number
                  }
                  Update: {
                    "code_hash"?: string,"created_at"?: string,"created_by"?: string | null,"expires_at"?: string,"group_id"?: string,"id"?: string,"max_uses"?: number,"member_id"?: string | null,"revoked_at"?: string | null,"uses"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "fishing_group_invites_group_id_fkey"
      columns: ["group_id"]
isOneToOne: false
      referencedRelation: "fishing_groups"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fishing_group_invites_group_id_member_id_fkey"
      columns: ["group_id","member_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"fishing_group_members": {
                  Row: {
                    "ended_at": string | null,"group_id": string,"id": string,"joined_at": string,"kind": string,"name": string | null,"role": string,"state": string,"user_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ended_at"?: string | null,"group_id": string,"id"?: string,"joined_at"?: string,"kind": string,"name"?: string | null,"role"?: string,"state"?: string,"user_id"?: string | null
                  }
                  Update: {
                    "ended_at"?: string | null,"group_id"?: string,"id"?: string,"joined_at"?: string,"kind"?: string,"name"?: string | null,"role"?: string,"state"?: string,"user_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fishing_group_members_group_id_fkey"
      columns: ["group_id"]
isOneToOne: false
      referencedRelation: "fishing_groups"
      referencedColumns: ["id"]
    }
                  ]
                },"fishing_groups": {
                  Row: {
                    "about": string | null,"client_key": string,"created_at": string,"created_by": string | null,"currency": string,"id": string,"moderation_state": string,"name": string,"state": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "about"?: string | null,"client_key": string,"created_at"?: string,"created_by"?: string | null,"currency": string,"id"?: string,"moderation_state"?: string,"name": string,"state"?: string,"updated_at"?: string
                  }
                  Update: {
                    "about"?: string | null,"client_key"?: string,"created_at"?: string,"created_by"?: string | null,"currency"?: string,"id"?: string,"moderation_state"?: string,"name"?: string,"state"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    
                  ]
                },"fishing_regulations": {
                  Row: {
                    "body_ar": string | null,"body_en": string,"body_hi": string | null,"body_ml": string | null,"category": string,"created_at": string,"created_by": string | null,"effective_from": string,"effective_until": string | null,"id": string,"indicative": boolean,"region_id": string,"species_id": string | null,"title_ar": string | null,"title_en": string,"title_hi": string | null,"title_ml": string | null,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "body_ar"?: string | null,"body_en"?: string,"body_hi"?: string | null,"body_ml"?: string | null,"category": string,"created_at"?: string,"created_by"?: string | null,"effective_from": string,"effective_until"?: string | null,"id"?: string,"indicative"?: boolean,"region_id": string,"species_id"?: string | null,"title_ar"?: string | null,"title_en": string,"title_hi"?: string | null,"title_ml"?: string | null,"updated_at"?: string
                  }
                  Update: {
                    "body_ar"?: string | null,"body_en"?: string,"body_hi"?: string | null,"body_ml"?: string | null,"category"?: string,"created_at"?: string,"created_by"?: string | null,"effective_from"?: string,"effective_until"?: string | null,"id"?: string,"indicative"?: boolean,"region_id"?: string,"species_id"?: string | null,"title_ar"?: string | null,"title_en"?: string,"title_hi"?: string | null,"title_ml"?: string | null,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fishing_regulations_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fishing_regulations_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    }
                  ]
                },"follows": {
                  Row: {
                    "created_at": string,"followee_id": string,"follower_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"followee_id": string,"follower_id": string
                  }
                  Update: {
                    "created_at"?: string,"followee_id"?: string,"follower_id"?: string
                  }
                  Relationships: [
                    
                  ]
                },"gear_items": {
                  Row: {
                    "brand": string | null,"category": string,"created_at": string,"id": string,"model": string | null,"name": string,"notes": string | null,"photo_url": string | null,"price_paid": number | null,"purchased_at": string | null,"series": string | null,"specs": NonNullable<Json>,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "brand"?: string | null,"category": string,"created_at"?: string,"id"?: string,"model"?: string | null,"name": string,"notes"?: string | null,"photo_url"?: string | null,"price_paid"?: number | null,"purchased_at"?: string | null,"series"?: string | null,"specs"?: NonNullable<Json>,"updated_at"?: string,"user_id"?: string
                  }
                  Update: {
                    "brand"?: string | null,"category"?: string,"created_at"?: string,"id"?: string,"model"?: string | null,"name"?: string,"notes"?: string | null,"photo_url"?: string | null,"price_paid"?: number | null,"purchased_at"?: string | null,"series"?: string | null,"specs"?: NonNullable<Json>,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "gear_items_user_id_fkey"
      columns: ["user_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"gear_maintenance": {
                  Row: {
                    "created_at": string,"gear_item_id": string,"id": string,"interval_days": number | null,"interval_sessions": number | null,"last_done_at": string | null,"last_done_session_count": number | null,"notes": string | null,"task": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"gear_item_id": string,"id"?: string,"interval_days"?: number | null,"interval_sessions"?: number | null,"last_done_at"?: string | null,"last_done_session_count"?: number | null,"notes"?: string | null,"task": string,"updated_at"?: string
                  }
                  Update: {
                    "created_at"?: string,"gear_item_id"?: string,"id"?: string,"interval_days"?: number | null,"interval_sessions"?: number | null,"last_done_at"?: string | null,"last_done_session_count"?: number | null,"notes"?: string | null,"task"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "gear_maintenance_gear_item_id_fkey"
      columns: ["gear_item_id"]
isOneToOne: false
      referencedRelation: "gear_items"
      referencedColumns: ["id"]
    }
                  ]
                },"gear_scan_runs": {
                  Row: {
                    "cost_minor": number,"created_at": string,"error_code": string | null,"finished_at": string | null,"id": string,"latency_ms": number | null,"model_version": string | null,"owner_id": string,"provider_key": string,"result": NonNullable<Json>,"status": string
                  }
                  ComputedFields: never
                  Insert: {
                    "cost_minor"?: number,"created_at"?: string,"error_code"?: string | null,"finished_at"?: string | null,"id"?: string,"latency_ms"?: number | null,"model_version"?: string | null,"owner_id": string,"provider_key": string,"result"?: NonNullable<Json>,"status"?: string
                  }
                  Update: {
                    "cost_minor"?: number,"created_at"?: string,"error_code"?: string | null,"finished_at"?: string | null,"id"?: string,"latency_ms"?: number | null,"model_version"?: string | null,"owner_id"?: string,"provider_key"?: string,"result"?: NonNullable<Json>,"status"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "gear_scan_runs_provider_key_fkey"
      columns: ["provider_key"]
isOneToOne: false
      referencedRelation: "ai_providers"
      referencedColumns: ["key"]
    }
                  ]
                },"group_expense_flags": {
                  Row: {
                    "created_at": string,"expense_id": string,"group_id": string,"id": string,"member_id": string,"reason": string,"settled_at": string | null,"settled_by": string | null,"settled_note": string | null,"state": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"expense_id": string,"group_id": string,"id"?: string,"member_id": string,"reason": string,"settled_at"?: string | null,"settled_by"?: string | null,"settled_note"?: string | null,"state"?: string
                  }
                  Update: {
                    "created_at"?: string,"expense_id"?: string,"group_id"?: string,"id"?: string,"member_id"?: string,"reason"?: string,"settled_at"?: string | null,"settled_by"?: string | null,"settled_note"?: string | null,"state"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_expense_flags_group_id_expense_id_fkey"
      columns: ["group_id","expense_id"]
isOneToOne: false
      referencedRelation: "group_expenses"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_expense_flags_group_id_member_id_fkey"
      columns: ["group_id","member_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_expense_flags_group_id_settled_by_fkey"
      columns: ["group_id","settled_by"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_expense_payers": {
                  Row: {
                    "amount_minor": number,"expense_id": string,"group_id": string,"member_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "amount_minor": number,"expense_id": string,"group_id": string,"member_id": string
                  }
                  Update: {
                    "amount_minor"?: number,"expense_id"?: string,"group_id"?: string,"member_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_expense_payers_group_id_expense_id_fkey"
      columns: ["group_id","expense_id"]
isOneToOne: false
      referencedRelation: "group_expenses"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_expense_payers_group_id_member_id_fkey"
      columns: ["group_id","member_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_expense_splits": {
                  Row: {
                    "amount_minor": number,"expense_id": string,"group_id": string,"member_id": string,"value": number
                  }
                  ComputedFields: never
                  Insert: {
                    "amount_minor": number,"expense_id": string,"group_id": string,"member_id": string,"value": number
                  }
                  Update: {
                    "amount_minor"?: number,"expense_id"?: string,"group_id"?: string,"member_id"?: string,"value"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_expense_splits_group_id_expense_id_fkey"
      columns: ["group_id","expense_id"]
isOneToOne: false
      referencedRelation: "group_expenses"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_expense_splits_group_id_member_id_fkey"
      columns: ["group_id","member_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_expenses": {
                  Row: {
                    "amount_minor": number,"category": string,"client_key": string,"created_at": string,"created_by": string,"description": string,"group_id": string,"id": string,"kind": string,"ledger_id": string,"note": string | null,"spent_on": string,"split_method": string,"state": string,"updated_at": string,"version": number
                  }
                  ComputedFields: never
                  Insert: {
                    "amount_minor": number,"category": string,"client_key": string,"created_at"?: string,"created_by": string,"description": string,"group_id": string,"id"?: string,"kind"?: string,"ledger_id": string,"note"?: string | null,"spent_on": string,"split_method": string,"state"?: string,"updated_at"?: string,"version"?: number
                  }
                  Update: {
                    "amount_minor"?: number,"category"?: string,"client_key"?: string,"created_at"?: string,"created_by"?: string,"description"?: string,"group_id"?: string,"id"?: string,"kind"?: string,"ledger_id"?: string,"note"?: string | null,"spent_on"?: string,"split_method"?: string,"state"?: string,"updated_at"?: string,"version"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_expenses_group_id_created_by_fkey"
      columns: ["group_id","created_by"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_expenses_group_id_ledger_id_fkey"
      columns: ["group_id","ledger_id"]
isOneToOne: false
      referencedRelation: "group_ledgers"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_history": {
                  Row: {
                    "action": string,"actor_id": string | null,"created_at": string,"detail": NonNullable<Json>,"expense_id": string | null,"group_id": string,"id": number,"ledger_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "action": string,"actor_id"?: string | null,"created_at"?: string,"detail"?: NonNullable<Json>,"expense_id"?: string | null,"group_id": string,"id"?: never,"ledger_id"?: string | null
                  }
                  Update: {
                    "action"?: string,"actor_id"?: string | null,"created_at"?: string,"detail"?: NonNullable<Json>,"expense_id"?: string | null,"group_id"?: string,"id"?: never,"ledger_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_history_group_id_actor_id_fkey"
      columns: ["group_id","actor_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_history_group_id_fkey"
      columns: ["group_id"]
isOneToOne: false
      referencedRelation: "fishing_groups"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "group_history_group_id_ledger_id_fkey"
      columns: ["group_id","ledger_id"]
isOneToOne: false
      referencedRelation: "group_ledgers"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_ledgers": {
                  Row: {
                    "created_at": string,"currency": string,"group_id": string,"id": string,"state": string,"trip_id": string | null,"updated_at": string,"version": number
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"currency": string,"group_id": string,"id"?: string,"state"?: string,"trip_id"?: string | null,"updated_at"?: string,"version"?: number
                  }
                  Update: {
                    "created_at"?: string,"currency"?: string,"group_id"?: string,"id"?: string,"state"?: string,"trip_id"?: string | null,"updated_at"?: string,"version"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_ledgers_group_id_fkey"
      columns: ["group_id"]
isOneToOne: false
      referencedRelation: "fishing_groups"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "group_ledgers_group_id_trip_id_fkey"
      columns: ["group_id","trip_id"]
isOneToOne: false
      referencedRelation: "group_trips"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_payments": {
                  Row: {
                    "amount_minor": number,"client_key": string,"confirmed_at": string | null,"confirmed_by": string | null,"created_at": string,"created_by": string,"from_member": string,"group_id": string,"id": string,"item_id": string,"ledger_id": string,"method": string,"note": string | null,"paid_on": string,"reason": string | null,"state": string,"to_member": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "amount_minor": number,"client_key": string,"confirmed_at"?: string | null,"confirmed_by"?: string | null,"created_at"?: string,"created_by": string,"from_member": string,"group_id": string,"id"?: string,"item_id": string,"ledger_id": string,"method": string,"note"?: string | null,"paid_on": string,"reason"?: string | null,"state": string,"to_member": string,"updated_at"?: string
                  }
                  Update: {
                    "amount_minor"?: number,"client_key"?: string,"confirmed_at"?: string | null,"confirmed_by"?: string | null,"created_at"?: string,"created_by"?: string,"from_member"?: string,"group_id"?: string,"id"?: string,"item_id"?: string,"ledger_id"?: string,"method"?: string,"note"?: string | null,"paid_on"?: string,"reason"?: string | null,"state"?: string,"to_member"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_payments_group_id_confirmed_by_fkey"
      columns: ["group_id","confirmed_by"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_payments_group_id_created_by_fkey"
      columns: ["group_id","created_by"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_payments_group_id_from_member_fkey"
      columns: ["group_id","from_member"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_payments_group_id_item_id_fkey"
      columns: ["group_id","item_id"]
isOneToOne: false
      referencedRelation: "group_settlement_items"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_payments_group_id_ledger_id_fkey"
      columns: ["group_id","ledger_id"]
isOneToOne: false
      referencedRelation: "group_ledgers"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_payments_group_id_to_member_fkey"
      columns: ["group_id","to_member"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_settlement_items": {
                  Row: {
                    "amount_minor": number,"from_member": string,"group_id": string,"id": string,"settlement_id": string,"to_member": string
                  }
                  ComputedFields: never
                  Insert: {
                    "amount_minor": number,"from_member": string,"group_id": string,"id"?: string,"settlement_id": string,"to_member": string
                  }
                  Update: {
                    "amount_minor"?: number,"from_member"?: string,"group_id"?: string,"id"?: string,"settlement_id"?: string,"to_member"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_settlement_items_group_id_from_member_fkey"
      columns: ["group_id","from_member"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_settlement_items_group_id_settlement_id_fkey"
      columns: ["group_id","settlement_id"]
isOneToOne: false
      referencedRelation: "group_settlements"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_settlement_items_group_id_to_member_fkey"
      columns: ["group_id","to_member"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_settlements": {
                  Row: {
                    "finalised_at": string,"finalised_by": string,"group_id": string,"id": string,"ledger_id": string,"proven": boolean,"state": string,"superseded_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "finalised_at"?: string,"finalised_by": string,"group_id": string,"id"?: string,"ledger_id": string,"proven": boolean,"state"?: string,"superseded_at"?: string | null
                  }
                  Update: {
                    "finalised_at"?: string,"finalised_by"?: string,"group_id"?: string,"id"?: string,"ledger_id"?: string,"proven"?: boolean,"state"?: string,"superseded_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_settlements_group_id_finalised_by_fkey"
      columns: ["group_id","finalised_by"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_settlements_group_id_ledger_id_fkey"
      columns: ["group_id","ledger_id"]
isOneToOne: false
      referencedRelation: "group_ledgers"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_split_presets": {
                  Row: {
                    "created_at": string,"group_id": string,"id": string,"method": string,"name": string,"splits": NonNullable<Json>
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"group_id": string,"id"?: string,"method": string,"name": string,"splits": NonNullable<Json>
                  }
                  Update: {
                    "created_at"?: string,"group_id"?: string,"id"?: string,"method"?: string,"name"?: string,"splits"?: NonNullable<Json>
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_split_presets_group_id_fkey"
      columns: ["group_id"]
isOneToOne: false
      referencedRelation: "fishing_groups"
      referencedColumns: ["id"]
    }
                  ]
                },"group_trip_items": {
                  Row: {
                    "created_at": string,"done": boolean,"group_id": string,"id": string,"label": string,"member_id": string | null,"trip_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"done"?: boolean,"group_id": string,"id"?: string,"label": string,"member_id"?: string | null,"trip_id": string
                  }
                  Update: {
                    "created_at"?: string,"done"?: boolean,"group_id"?: string,"id"?: string,"label"?: string,"member_id"?: string | null,"trip_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_trip_items_group_id_member_id_fkey"
      columns: ["group_id","member_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_trip_items_group_id_trip_id_fkey"
      columns: ["group_id","trip_id"]
isOneToOne: false
      referencedRelation: "group_trips"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_trip_members": {
                  Row: {
                    "added_at": string,"answer": string | null,"group_id": string,"member_id": string,"trip_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "added_at"?: string,"answer"?: string | null,"group_id": string,"member_id": string,"trip_id": string
                  }
                  Update: {
                    "added_at"?: string,"answer"?: string | null,"group_id"?: string,"member_id"?: string,"trip_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_trip_members_group_id_member_id_fkey"
      columns: ["group_id","member_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    },{
      foreignKeyName: "group_trip_members_group_id_trip_id_fkey"
      columns: ["group_id","trip_id"]
isOneToOne: false
      referencedRelation: "group_trips"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"group_trips": {
                  Row: {
                    "client_key": string,"created_at": string,"ends_at": string | null,"group_id": string,"id": string,"meeting_point": string | null,"name": string,"notes": string | null,"organiser_id": string,"starts_at": string,"state": string,"time_zone": string,"updated_at": string,"version": number
                  }
                  ComputedFields: never
                  Insert: {
                    "client_key": string,"created_at"?: string,"ends_at"?: string | null,"group_id": string,"id"?: string,"meeting_point"?: string | null,"name": string,"notes"?: string | null,"organiser_id": string,"starts_at": string,"state"?: string,"time_zone": string,"updated_at"?: string,"version"?: number
                  }
                  Update: {
                    "client_key"?: string,"created_at"?: string,"ends_at"?: string | null,"group_id"?: string,"id"?: string,"meeting_point"?: string | null,"name"?: string,"notes"?: string | null,"organiser_id"?: string,"starts_at"?: string,"state"?: string,"time_zone"?: string,"updated_at"?: string,"version"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "group_trips_group_id_fkey"
      columns: ["group_id"]
isOneToOne: false
      referencedRelation: "fishing_groups"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "group_trips_group_id_organiser_id_fkey"
      columns: ["group_id","organiser_id"]
isOneToOne: false
      referencedRelation: "fishing_group_members"
      referencedColumns: ["group_id","id"]
    }
                  ]
                },"identification_runs": {
                  Row: {
                    "candidates": NonNullable<Json>,"catch_id": string | null,"cost_minor": number,"created_at": string,"error_code": string | null,"finished_at": string | null,"id": string,"latency_ms": number | null,"model_version": string | null,"owner_id": string,"provider_key": string,"status": string
                  }
                  ComputedFields: never
                  Insert: {
                    "candidates"?: NonNullable<Json>,"catch_id"?: string | null,"cost_minor"?: number,"created_at"?: string,"error_code"?: string | null,"finished_at"?: string | null,"id"?: string,"latency_ms"?: number | null,"model_version"?: string | null,"owner_id": string,"provider_key": string,"status"?: string
                  }
                  Update: {
                    "candidates"?: NonNullable<Json>,"catch_id"?: string | null,"cost_minor"?: number,"created_at"?: string,"error_code"?: string | null,"finished_at"?: string | null,"id"?: string,"latency_ms"?: number | null,"model_version"?: string | null,"owner_id"?: string,"provider_key"?: string,"status"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "identification_runs_catch_id_fkey"
      columns: ["catch_id"]
isOneToOne: false
      referencedRelation: "catches"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "identification_runs_provider_key_fkey"
      columns: ["provider_key"]
isOneToOne: false
      referencedRelation: "ai_providers"
      referencedColumns: ["key"]
    }
                  ]
                },"inventory": {
                  Row: {
                    "on_hand": number,"reserved": number,"updated_at": string,"variant_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "on_hand"?: number,"reserved"?: number,"updated_at"?: string,"variant_id": string
                  }
                  Update: {
                    "on_hand"?: number,"reserved"?: number,"updated_at"?: string,"variant_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "inventory_variant_id_fkey"
      columns: ["variant_id"]
isOneToOne: true
      referencedRelation: "product_variants"
      referencedColumns: ["id"]
    }
                  ]
                },"inventory_movements": {
                  Row: {
                    "at": string,"by_user": string | null,"delta": number,"id": number,"kind": string,"note": string | null,"ref_id": string | null,"variant_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "at"?: string,"by_user"?: string | null,"delta": number,"id"?: never,"kind": string,"note"?: string | null,"ref_id"?: string | null,"variant_id": string
                  }
                  Update: {
                    "at"?: string,"by_user"?: string | null,"delta"?: number,"id"?: never,"kind"?: string,"note"?: string | null,"ref_id"?: string | null,"variant_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "inventory_movements_variant_id_fkey"
      columns: ["variant_id"]
isOneToOne: false
      referencedRelation: "product_variants"
      referencedColumns: ["id"]
    }
                  ]
                },"line_history": {
                  Row: {
                    "created_at": string,"gear_item_id": string,"id": string,"line_brand": string | null,"line_strength_lb": number | null,"line_type": string,"replaced_at": string | null,"session_count_at_replace": number | null,"spooled_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"gear_item_id": string,"id"?: string,"line_brand"?: string | null,"line_strength_lb"?: number | null,"line_type": string,"replaced_at"?: string | null,"session_count_at_replace"?: number | null,"spooled_at": string
                  }
                  Update: {
                    "created_at"?: string,"gear_item_id"?: string,"id"?: string,"line_brand"?: string | null,"line_strength_lb"?: number | null,"line_type"?: string,"replaced_at"?: string | null,"session_count_at_replace"?: number | null,"spooled_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "line_history_gear_item_id_fkey"
      columns: ["gear_item_id"]
isOneToOne: false
      referencedRelation: "gear_items"
      referencedColumns: ["id"]
    }
                  ]
                },"moderation_actions": {
                  Row: {
                    "author_id": string | null,"created_at": string,"decision": string,"id": string,"moderator_id": string | null,"reason": string,"target_id": string,"target_kind": string
                  }
                  ComputedFields: never
                  Insert: {
                    "author_id"?: string | null,"created_at"?: string,"decision": string,"id"?: string,"moderator_id"?: string | null,"reason": string,"target_id": string,"target_kind": string
                  }
                  Update: {
                    "author_id"?: string | null,"created_at"?: string,"decision"?: string,"id"?: string,"moderator_id"?: string | null,"reason"?: string,"target_id"?: string,"target_kind"?: string
                  }
                  Relationships: [
                    
                  ]
                },"notification_prefs": {
                  Row: {
                    "category": string,"enabled": boolean,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "category": string,"enabled": boolean,"user_id": string
                  }
                  Update: {
                    "category"?: string,"enabled"?: boolean,"user_id"?: string
                  }
                  Relationships: [
                    
                  ]
                },"notifications": {
                  Row: {
                    "advisory_id": string | null,"category": string,"count": number,"created_at": string,"dedupe_key": string | null,"event_id": string | null,"id": string,"kind": string,"payload": NonNullable<Json>,"post_id": string | null,"push_attempts": number,"push_claimed_at": string | null,"push_state": string,"pushed_at": string | null,"read_at": string | null,"ticket_id": string | null,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "advisory_id"?: string | null,"category": string,"count"?: number,"created_at"?: string,"dedupe_key"?: string | null,"event_id"?: string | null,"id"?: string,"kind": string,"payload"?: NonNullable<Json>,"post_id"?: string | null,"push_attempts"?: number,"push_claimed_at"?: string | null,"push_state"?: string,"pushed_at"?: string | null,"read_at"?: string | null,"ticket_id"?: string | null,"user_id": string
                  }
                  Update: {
                    "advisory_id"?: string | null,"category"?: string,"count"?: number,"created_at"?: string,"dedupe_key"?: string | null,"event_id"?: string | null,"id"?: string,"kind"?: string,"payload"?: NonNullable<Json>,"post_id"?: string | null,"push_attempts"?: number,"push_claimed_at"?: string | null,"push_state"?: string,"pushed_at"?: string | null,"read_at"?: string | null,"ticket_id"?: string | null,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "notifications_advisory_id_fkey"
      columns: ["advisory_id"]
isOneToOne: false
      referencedRelation: "advisories"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "notifications_event_id_fkey"
      columns: ["event_id"]
isOneToOne: false
      referencedRelation: "events"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "notifications_post_id_fkey"
      columns: ["post_id"]
isOneToOne: false
      referencedRelation: "posts"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "notifications_ticket_id_fkey"
      columns: ["ticket_id"]
isOneToOne: false
      referencedRelation: "tickets"
      referencedColumns: ["id"]
    }
                  ]
                },"offer_claims": {
                  Row: {
                    "code_hash": string,"code_hint": string,"created_at": string,"expires_at": string,"id": string,"offer_id": string,"purchase_amount": number | null,"redeemed_at": string | null,"redeemed_by": string | null,"shop_id": string,"state": string,"user_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "code_hash": string,"code_hint": string,"created_at"?: string,"expires_at": string,"id"?: string,"offer_id": string,"purchase_amount"?: number | null,"redeemed_at"?: string | null,"redeemed_by"?: string | null,"shop_id": string,"state"?: string,"user_id"?: string | null
                  }
                  Update: {
                    "code_hash"?: string,"code_hint"?: string,"created_at"?: string,"expires_at"?: string,"id"?: string,"offer_id"?: string,"purchase_amount"?: number | null,"redeemed_at"?: string | null,"redeemed_by"?: string | null,"shop_id"?: string,"state"?: string,"user_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "offer_claims_offer_id_fkey"
      columns: ["offer_id"]
isOneToOne: false
      referencedRelation: "offers"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "offer_claims_shop_id_fkey"
      columns: ["shop_id"]
isOneToOne: false
      referencedRelation: "shops"
      referencedColumns: ["id"]
    }
                  ]
                },"offer_clicks": {
                  Row: {
                    "clicks": number,"day": string,"offer_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "clicks"?: number,"day"?: string,"offer_id": string
                  }
                  Update: {
                    "clicks"?: number,"day"?: string,"offer_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "offer_clicks_offer_id_fkey"
      columns: ["offer_id"]
isOneToOne: false
      referencedRelation: "offers"
      referencedColumns: ["id"]
    }
                  ]
                },"offer_translations": {
                  Row: {
                    "details": string | null,"locale": string,"offer_id": string,"terms": string | null,"title": string
                  }
                  ComputedFields: never
                  Insert: {
                    "details"?: string | null,"locale": string,"offer_id": string,"terms"?: string | null,"title": string
                  }
                  Update: {
                    "details"?: string | null,"locale"?: string,"offer_id"?: string,"terms"?: string | null,"title"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "offer_translations_offer_id_fkey"
      columns: ["offer_id"]
isOneToOne: false
      referencedRelation: "offers"
      referencedColumns: ["id"]
    }
                  ]
                },"offers": {
                  Row: {
                    "claim_days": number,"created_at": string,"created_by": string | null,"ends_at": string,"fulfilment": string,"id": string,"max_claims": number | null,"original_price": number | null,"price": number | null,"published_at": string | null,"shop_id": string,"sponsored": boolean,"starts_at": string,"state": string,"stock": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "claim_days"?: number,"created_at"?: string,"created_by"?: string | null,"ends_at": string,"fulfilment"?: string,"id"?: string,"max_claims"?: number | null,"original_price"?: number | null,"price"?: number | null,"published_at"?: string | null,"shop_id": string,"sponsored"?: boolean,"starts_at"?: string,"state"?: string,"stock"?: string,"updated_at"?: string
                  }
                  Update: {
                    "claim_days"?: number,"created_at"?: string,"created_by"?: string | null,"ends_at"?: string,"fulfilment"?: string,"id"?: string,"max_claims"?: number | null,"original_price"?: number | null,"price"?: number | null,"published_at"?: string | null,"shop_id"?: string,"sponsored"?: boolean,"starts_at"?: string,"state"?: string,"stock"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "offers_shop_id_fkey"
      columns: ["shop_id"]
isOneToOne: false
      referencedRelation: "shops"
      referencedColumns: ["id"]
    }
                  ]
                },"order_events": {
                  Row: {
                    "actor": string,"at": string,"by_user": string | null,"from_state": string | null,"id": number,"note": string | null,"order_id": string,"to_state": string
                  }
                  ComputedFields: never
                  Insert: {
                    "actor": string,"at"?: string,"by_user"?: string | null,"from_state"?: string | null,"id"?: never,"note"?: string | null,"order_id": string,"to_state": string
                  }
                  Update: {
                    "actor"?: string,"at"?: string,"by_user"?: string | null,"from_state"?: string | null,"id"?: never,"note"?: string | null,"order_id"?: string,"to_state"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "order_events_order_id_fkey"
      columns: ["order_id"]
isOneToOne: false
      referencedRelation: "orders"
      referencedColumns: ["id"]
    }
                  ]
                },"order_items": {
                  Row: {
                    "id": string,"line_minor": number,"order_id": string,"product_name": string,"qty": number,"unit_price_minor": number,"variant_id": string | null,"variant_label": string
                  }
                  ComputedFields: never
                  Insert: {
                    "id"?: string,"line_minor": number,"order_id": string,"product_name": string,"qty": number,"unit_price_minor": number,"variant_id"?: string | null,"variant_label": string
                  }
                  Update: {
                    "id"?: string,"line_minor"?: number,"order_id"?: string,"product_name"?: string,"qty"?: number,"unit_price_minor"?: number,"variant_id"?: string | null,"variant_label"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "order_items_order_id_fkey"
      columns: ["order_id"]
isOneToOne: false
      referencedRelation: "orders"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "order_items_variant_id_fkey"
      columns: ["variant_id"]
isOneToOne: false
      referencedRelation: "product_variants"
      referencedColumns: ["id"]
    }
                  ]
                },"orders": {
                  Row: {
                    "buyer_id": string | null,"client_key": string,"closed_at": string | null,"created_at": string,"currency": string,"discount_minor": number,"expires_at": string,"fulfilment": string,"id": string,"ready_at": string | null,"ref": string,"shipping_minor": number,"shop_id": string,"state": string,"subtotal_minor": number,"total_minor": number,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "buyer_id"?: string | null,"client_key": string,"closed_at"?: string | null,"created_at"?: string,"currency": string,"discount_minor"?: number,"expires_at": string,"fulfilment"?: string,"id"?: string,"ready_at"?: string | null,"ref": string,"shipping_minor"?: number,"shop_id": string,"state"?: string,"subtotal_minor": number,"total_minor": number,"updated_at"?: string
                  }
                  Update: {
                    "buyer_id"?: string | null,"client_key"?: string,"closed_at"?: string | null,"created_at"?: string,"currency"?: string,"discount_minor"?: number,"expires_at"?: string,"fulfilment"?: string,"id"?: string,"ready_at"?: string | null,"ref"?: string,"shipping_minor"?: number,"shop_id"?: string,"state"?: string,"subtotal_minor"?: number,"total_minor"?: number,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "orders_shop_id_fkey"
      columns: ["shop_id"]
isOneToOne: false
      referencedRelation: "shops"
      referencedColumns: ["id"]
    }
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
                },"post_comments": {
                  Row: {
                    "author_id": string,"body": string,"created_at": string,"deleted_at": string | null,"id": string,"moderation_state": string,"post_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "author_id": string,"body": string,"created_at"?: string,"deleted_at"?: string | null,"id"?: string,"moderation_state"?: string,"post_id": string
                  }
                  Update: {
                    "author_id"?: string,"body"?: string,"created_at"?: string,"deleted_at"?: string | null,"id"?: string,"moderation_state"?: string,"post_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "post_comments_post_id_fkey"
      columns: ["post_id"]
isOneToOne: false
      referencedRelation: "posts"
      referencedColumns: ["id"]
    }
                  ]
                },"post_photos": {
                  Row: {
                    "created_at": string,"height": number | null,"id": string,"object_path": string,"post_id": string,"sort_order": number,"width": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"height"?: number | null,"id"?: string,"object_path": string,"post_id": string,"sort_order"?: number,"width"?: number | null
                  }
                  Update: {
                    "created_at"?: string,"height"?: number | null,"id"?: string,"object_path"?: string,"post_id"?: string,"sort_order"?: number,"width"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "post_photos_post_id_fkey"
      columns: ["post_id"]
isOneToOne: false
      referencedRelation: "posts"
      referencedColumns: ["id"]
    }
                  ]
                },"post_reactions": {
                  Row: {
                    "created_at": string,"post_id": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"post_id": string,"user_id": string
                  }
                  Update: {
                    "created_at"?: string,"post_id"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "post_reactions_post_id_fkey"
      columns: ["post_id"]
isOneToOne: false
      referencedRelation: "posts"
      referencedColumns: ["id"]
    }
                  ]
                },"posts": {
                  Row: {
                    "author_id": string,"body": string | null,"catch_id": string | null,"caught_on": string | null,"created_at": string,"deleted_at": string | null,"id": string,"kind": string,"length_mm": number | null,"locale": string,"moderation_state": string,"region_id": string,"released": boolean | null,"species_id": string | null,"updated_at": string,"water_type": string | null,"weight_g": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "author_id": string,"body"?: string | null,"catch_id"?: string | null,"caught_on"?: string | null,"created_at"?: string,"deleted_at"?: string | null,"id"?: string,"kind": string,"length_mm"?: number | null,"locale": string,"moderation_state"?: string,"region_id": string,"released"?: boolean | null,"species_id"?: string | null,"updated_at"?: string,"water_type"?: string | null,"weight_g"?: number | null
                  }
                  Update: {
                    "author_id"?: string,"body"?: string | null,"catch_id"?: string | null,"caught_on"?: string | null,"created_at"?: string,"deleted_at"?: string | null,"id"?: string,"kind"?: string,"length_mm"?: number | null,"locale"?: string,"moderation_state"?: string,"region_id"?: string,"released"?: boolean | null,"species_id"?: string | null,"updated_at"?: string,"water_type"?: string | null,"weight_g"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "posts_catch_id_fkey"
      columns: ["catch_id"]
isOneToOne: false
      referencedRelation: "catches"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "posts_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "posts_species_id_fkey"
      columns: ["species_id"]
isOneToOne: false
      referencedRelation: "species"
      referencedColumns: ["id"]
    }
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
                },"product_translations": {
                  Row: {
                    "description": string | null,"locale": string,"name": string,"product_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "description"?: string | null,"locale": string,"name": string,"product_id": string
                  }
                  Update: {
                    "description"?: string | null,"locale"?: string,"name"?: string,"product_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "product_translations_product_id_fkey"
      columns: ["product_id"]
isOneToOne: false
      referencedRelation: "products"
      referencedColumns: ["id"]
    }
                  ]
                },"product_variants": {
                  Row: {
                    "active": boolean,"created_at": string,"currency": string,"id": string,"label": string,"price_minor": number,"product_id": string,"sku": string | null,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "active"?: boolean,"created_at"?: string,"currency"?: string,"id"?: string,"label": string,"price_minor": number,"product_id": string,"sku"?: string | null,"updated_at"?: string
                  }
                  Update: {
                    "active"?: boolean,"created_at"?: string,"currency"?: string,"id"?: string,"label"?: string,"price_minor"?: number,"product_id"?: string,"sku"?: string | null,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "product_variants_product_id_fkey"
      columns: ["product_id"]
isOneToOne: false
      referencedRelation: "products"
      referencedColumns: ["id"]
    }
                  ]
                },"products": {
                  Row: {
                    "created_at": string,"created_by": string | null,"delivery": boolean,"id": string,"pickup": boolean,"published_at": string | null,"shop_id": string,"state": string,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"delivery"?: boolean,"id"?: string,"pickup"?: boolean,"published_at"?: string | null,"shop_id": string,"state"?: string,"updated_at"?: string
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"delivery"?: boolean,"id"?: string,"pickup"?: boolean,"published_at"?: string | null,"shop_id"?: string,"state"?: string,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "products_shop_id_fkey"
      columns: ["shop_id"]
isOneToOne: false
      referencedRelation: "shops"
      referencedColumns: ["id"]
    }
                  ]
                },"profiles": {
                  Row: {
                    "created_at": string,"display_name": string | null,"home_country_code": string | null,"home_lat": number | null,"home_lng": number | null,"home_name": string | null,"id": string,"locale": string,"region_id": string | null,"units": string,"updated_at": string,"version": number,"visibility": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"display_name"?: string | null,"home_country_code"?: string | null,"home_lat"?: number | null,"home_lng"?: number | null,"home_name"?: string | null,"id": string,"locale"?: string,"region_id"?: string | null,"units"?: string,"updated_at"?: string,"version"?: number,"visibility"?: string
                  }
                  Update: {
                    "created_at"?: string,"display_name"?: string | null,"home_country_code"?: string | null,"home_lat"?: number | null,"home_lng"?: number | null,"home_name"?: string | null,"id"?: string,"locale"?: string,"region_id"?: string | null,"units"?: string,"updated_at"?: string,"version"?: number,"visibility"?: string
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
                },"regulation_acknowledgements": {
                  Row: {
                    "acknowledged_at": string,"id": string,"regulation_id": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "acknowledged_at"?: string,"id"?: string,"regulation_id": string,"user_id": string
                  }
                  Update: {
                    "acknowledged_at"?: string,"id"?: string,"regulation_id"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "regulation_acknowledgements_regulation_id_fkey"
      columns: ["regulation_id"]
isOneToOne: false
      referencedRelation: "fishing_regulations"
      referencedColumns: ["id"]
    }
                  ]
                },"reports": {
                  Row: {
                    "created_at": string,"id": string,"note": string | null,"reason": string,"reporter_id": string,"resolved_at": string | null,"state": string,"target_id": string,"target_kind": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"id"?: string,"note"?: string | null,"reason": string,"reporter_id": string,"resolved_at"?: string | null,"state"?: string,"target_id": string,"target_kind": string
                  }
                  Update: {
                    "created_at"?: string,"id"?: string,"note"?: string | null,"reason"?: string,"reporter_id"?: string,"resolved_at"?: string | null,"state"?: string,"target_id"?: string,"target_kind"?: string
                  }
                  Relationships: [
                    
                  ]
                },"reservations": {
                  Row: {
                    "closed_at": string | null,"expires_at": string,"order_id": string,"qty": number,"state": string,"variant_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "closed_at"?: string | null,"expires_at": string,"order_id": string,"qty": number,"state"?: string,"variant_id": string
                  }
                  Update: {
                    "closed_at"?: string | null,"expires_at"?: string,"order_id"?: string,"qty"?: number,"state"?: string,"variant_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "reservations_order_id_fkey"
      columns: ["order_id"]
isOneToOne: false
      referencedRelation: "orders"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "reservations_variant_id_fkey"
      columns: ["variant_id"]
isOneToOne: false
      referencedRelation: "product_variants"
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
                },"shop_invites": {
                  Row: {
                    "code_hash": string,"created_at": string,"created_by": string | null,"expires_at": string,"id": string,"role": string,"shop_id": string,"used_at": string | null,"used_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "code_hash": string,"created_at"?: string,"created_by"?: string | null,"expires_at"?: string,"id"?: string,"role": string,"shop_id": string,"used_at"?: string | null,"used_by"?: string | null
                  }
                  Update: {
                    "code_hash"?: string,"created_at"?: string,"created_by"?: string | null,"expires_at"?: string,"id"?: string,"role"?: string,"shop_id"?: string,"used_at"?: string | null,"used_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "shop_invites_shop_id_fkey"
      columns: ["shop_id"]
isOneToOne: false
      referencedRelation: "shops"
      referencedColumns: ["id"]
    }
                  ]
                },"shop_staff": {
                  Row: {
                    "added_at": string,"role": string,"shop_id": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "added_at"?: string,"role": string,"shop_id": string,"user_id": string
                  }
                  Update: {
                    "added_at"?: string,"role"?: string,"shop_id"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "shop_staff_shop_id_fkey"
      columns: ["shop_id"]
isOneToOne: false
      referencedRelation: "shops"
      referencedColumns: ["id"]
    }
                  ]
                },"shops": {
                  Row: {
                    "about": string | null,"address": string,"created_at": string,"created_by": string | null,"delivery": boolean,"evidence_note": string | null,"hours": string | null,"id": string,"name": string,"phone": string | null,"pickup": boolean,"region_id": string,"slug": string,"state": string,"state_reason": string | null,"updated_at": string,"verified_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "about"?: string | null,"address": string,"created_at"?: string,"created_by"?: string | null,"delivery"?: boolean,"evidence_note"?: string | null,"hours"?: string | null,"id"?: string,"name": string,"phone"?: string | null,"pickup"?: boolean,"region_id": string,"slug": string,"state"?: string,"state_reason"?: string | null,"updated_at"?: string,"verified_at"?: string | null
                  }
                  Update: {
                    "about"?: string | null,"address"?: string,"created_at"?: string,"created_by"?: string | null,"delivery"?: boolean,"evidence_note"?: string | null,"hours"?: string | null,"id"?: string,"name"?: string,"phone"?: string | null,"pickup"?: boolean,"region_id"?: string,"slug"?: string,"state"?: string,"state_reason"?: string | null,"updated_at"?: string,"verified_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "shops_region_id_fkey"
      columns: ["region_id"]
isOneToOne: false
      referencedRelation: "regions"
      referencedColumns: ["id"]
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
                },"species_suggestions": {
                  Row: {
                    "created_at": string,"id": string,"locale": string,"note": string | null,"owner_id": string,"proposed_name": string,"reviewed_at": string | null,"scientific": string | null,"species_id": string | null,"state": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"id"?: string,"locale": string,"note"?: string | null,"owner_id"?: string,"proposed_name": string,"reviewed_at"?: string | null,"scientific"?: string | null,"species_id"?: string | null,"state"?: string
                  }
                  Update: {
                    "created_at"?: string,"id"?: string,"locale"?: string,"note"?: string | null,"owner_id"?: string,"proposed_name"?: string,"reviewed_at"?: string | null,"scientific"?: string | null,"species_id"?: string | null,"state"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "species_suggestions_species_id_fkey"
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
                },"ticket_messages": {
                  Row: {
                    "author_id": string | null,"body": string,"created_at": string,"from_staff": boolean,"id": string,"ticket_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "author_id"?: string | null,"body": string,"created_at"?: string,"from_staff"?: boolean,"id"?: string,"ticket_id": string
                  }
                  Update: {
                    "author_id"?: string | null,"body"?: string,"created_at"?: string,"from_staff"?: boolean,"id"?: string,"ticket_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "ticket_messages_ticket_id_fkey"
      columns: ["ticket_id"]
isOneToOne: false
      referencedRelation: "tickets"
      referencedColumns: ["id"]
    }
                  ]
                },"tickets": {
                  Row: {
                    "category": string,"created_at": string,"id": string,"state": string,"subject": string,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "category": string,"created_at"?: string,"id"?: string,"state"?: string,"subject": string,"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "category"?: string,"created_at"?: string,"id"?: string,"state"?: string,"subject"?: string,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    
                  ]
                },"trips": {
                  Row: {
                    "client_uuid": string,"created_at": string,"deleted_at": string | null,"ended_at": string | null,"id": string,"notes": string | null,"owner_id": string,"spot_id": string | null,"started_at": string,"updated_at": string,"version": number,"zero_catch": boolean
                  }
                  ComputedFields: never
                  Insert: {
                    "client_uuid": string,"created_at"?: string,"deleted_at"?: string | null,"ended_at"?: string | null,"id"?: string,"notes"?: string | null,"owner_id"?: string,"spot_id"?: string | null,"started_at": string,"updated_at"?: string,"version"?: number,"zero_catch"?: boolean
                  }
                  Update: {
                    "client_uuid"?: string,"created_at"?: string,"deleted_at"?: string | null,"ended_at"?: string | null,"id"?: string,"notes"?: string | null,"owner_id"?: string,"spot_id"?: string | null,"started_at"?: string,"updated_at"?: string,"version"?: number,"zero_catch"?: boolean
                  }
                  Relationships: [
                    {
      foreignKeyName: "trips_spot_id_fkey"
      columns: ["spot_id"]
isOneToOne: false
      referencedRelation: "private_spots"
      referencedColumns: ["id"]
    }
                  ]
                }
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "accept_club_invite":
{ Args: { "p_code": string }; Returns: string
                           },
"accept_shop_invite":
{ Args: { "p_code": string }; Returns: string
                           },
"acknowledge_regulation":
{ Args: { "p_regulation_id": string }; Returns: undefined
                           },
"add_comment":
{ Args: { "p_body": string,"p_post_id": string }; Returns: string
                           },
"add_named_group_member":
{ Args: { "p_group": string,"p_name": string }; Returns: string
                           },
"adjust_stock":
{ Args: { "p_delta": number,"p_note"?: string,"p_variant": string }; Returns: number
                           },
"admin_answer_ticket":
{ Args: { "p_body": string,"p_close": boolean,"p_reason": string,"p_ticket_id": string }; Returns: undefined
                           },
"admin_appeal_queue":
{ Args: { "p_reason"?: string }; Returns: {
              "appeal_body": string,"appeal_id": string,"appealed_at": string,"can_decide": boolean,"excerpt": string,"removal_reason": string,"target_id": string,"target_kind": string
            }[]
                           },
"admin_article_transition":
{ Args: { "p_action": string,"p_reason": string,"p_slug": string }; Returns: undefined
                           },
"admin_audit_log":
{ Args: { "p_limit"?: number,"p_reason"?: string }; Returns: {
              "action": string,"actor_aal": string,"actor_email": string,"entity_id": string,"entity_type": string,"id": number,"occurred_at": string,"reason": string
            }[]
                           },
"admin_club_queue":
{ Args: { "p_reason"?: string,"p_state"?: string }; Returns: {
              "contact": string,"created_at": string,"evidence_note": string,"id": string,"name": string,"owner_name": string,"region_code": string,"slug": string,"state": string
            }[]
                           },
"admin_decide_appeal":
{ Args: { "p_appeal_id": string,"p_decision": string,"p_reason": string }; Returns: undefined
                           },
"admin_delete_regulation":
{ Args: { "p_id": string,"p_reason": string }; Returns: undefined
                           },
"admin_list_advisories":
{ Args: { "p_reason"?: string }; Returns: {
              "ends_at": string,"id": string,"languages": (string)[],"region_code": string,"severity": string,"starts_at": string,"title": string
            }[]
                           },
"admin_list_articles":
{ Args: { "p_reason"?: string }; Returns: {
              "edited_by_me": boolean,"languages": (string)[],"published_at": string,"slug": string,"state": string,"texts": Json,"title": string,"topic": string,"updated_at": string
            }[]
                           },
"admin_list_flags":
{ Args: { "p_reason"?: string }; Returns: {
              "description": string,"enabled": boolean,"key": string,"updated_at": string
            }[]
                           },
"admin_list_regulations":
{ Args: { "p_reason"?: string }; Returns: {
              "body_ar": string,"body_en": string,"body_hi": string,"body_ml": string,"category": string,"effective_from": string,"effective_until": string,"id": string,"indicative": boolean,"region_code": string,"species_slug": string,"title_ar": string,"title_en": string,"title_hi": string,"title_ml": string,"updated_at": string
            }[]
                           },
"admin_moderate":
{ Args: { "p_decision": string,"p_id": string,"p_kind": string,"p_reason": string }; Returns: string
                           },
"admin_moderation_queue":
{ Args: { "p_reason"?: string }; Returns: {
              "author_name": string,"body": string,"district_name": string,"first_reported_at": string,"moderation_state": string,"open_reports": number,"post_id": string,"reasons": (string)[],"target_id": string,"target_kind": string
            }[]
                           },
"admin_order_summary":
{ Args: { "p_from": string,"p_reason": string,"p_to": string }; Returns: {
              "currency": string,"orders": number,"shop_id": string,"shop_name": string,"state": string,"value_minor": number
            }[]
                           },
"admin_orders":
{ Args: { "p_reason": string,"p_shop": string,"p_state": string }; Returns: {
              "closed_at": string,"created_at": string,"currency": string,"detail": Json,"id": string,"ref": string,"shop_name": string,"state": string,"total_minor": number
            }[]
                           },
"admin_post_advisory":
{ Args: { "p_ends_at": string,"p_reason": string,"p_region_code": string,"p_severity": string,"p_starts_at"?: string,"p_texts": Json }; Returns: string
                           },
"admin_save_article":
{ Args: { "p_reason": string,"p_slug": string,"p_texts": Json,"p_topic": string }; Returns: string
                           },
"admin_save_regulation":
{ Args: { "p_category": string,"p_effective_from": string,"p_effective_until"?: string,"p_id"?: string,"p_indicative"?: boolean,"p_reason": string,"p_region_code": string,"p_species_slug"?: string,"p_texts": Json }; Returns: string
                           },
"admin_set_club_state":
{ Args: { "p_club": string,"p_reason": string,"p_state": string }; Returns: undefined
                           },
"admin_set_shop_state":
{ Args: { "p_reason": string,"p_shop": string,"p_state": string }; Returns: undefined
                           },
"admin_shop_queue":
{ Args: { "p_reason"?: string,"p_state"?: string }; Returns: {
              "address": string,"created_at": string,"evidence_note": string,"id": string,"name": string,"owner_name": string,"phone": string,"region_code": string,"slug": string,"state": string
            }[]
                           },
"admin_species_names":
{ Args: { "p_reason"?: string,"p_slug": string }; Returns: {
              "common_name": string,"description": string,"locale": string
            }[]
                           },
"admin_species_queue":
{ Args: { "p_reason"?: string }; Returns: {
              "common_name": string,"habitat": string,"malayalam_name": string,"review_state": string,"scientific_name": string,"slug": string,"source": string
            }[]
                           },
"admin_species_suggestions":
{ Args: { "p_reason"?: string }; Returns: {
              "created_at": string,"id": string,"locale": string,"note": string,"proposed_name": string,"scientific": string
            }[]
                           },
"admin_ticket_messages":
{ Args: { "p_reason"?: string,"p_ticket_id": string }; Returns: {
              "body": string,"created_at": string,"from_staff": boolean,"id": string
            }[]
                           },
"admin_ticket_queue":
{ Args: { "p_reason"?: string,"p_state"?: string }; Returns: {
              "category": string,"created_at": string,"id": string,"member_name": string,"messages": number,"state": string,"subject": string,"updated_at": string
            }[]
                           },
"admin_withdraw_advisory":
{ Args: { "p_id": string,"p_reason": string }; Returns: undefined
                           },
"ai_provider_usage":
{ Args: { "p_reason"?: string }; Returns: {
              "calls_today": number,"cost_per_call_minor": number,"day_limit_minor": number,"display_name": string,"enabled": boolean,"key": string,"month_limit_minor": number,"spent_month_minor": number,"spent_today_minor": number
            }[]
                           },
"answer_group_trip":
{ Args: { "p_answer": string,"p_member"?: string,"p_trip": string }; Returns: undefined
                           },
"appeal_moderation":
{ Args: { "p_action_id": string,"p_body": string }; Returns: string
                           },
"apply_club":
{ Args: { "p_about"?: string,"p_contact"?: string,"p_evidence_note"?: string,"p_name": string,"p_region_code": string }; Returns: string
                           },
"apply_shop":
{ Args: { "p_about"?: string,"p_address": string,"p_delivery"?: boolean,"p_evidence_note"?: string,"p_hours"?: string,"p_name": string,"p_phone"?: string,"p_pickup"?: boolean,"p_region_code": string }; Returns: string
                           },
"attach_post_photo":
{ Args: { "p_height": number,"p_object_path": string,"p_post_id": string,"p_sort"?: number,"p_width": number }; Returns: string
                           },
"begin_conditions":
{ Args: { "p_lat": number,"p_lng": number }; Returns: {
              "cell": string,"lat": number,"lng": number,"payload": Json
            }[]
                           },
"begin_gear_scan":
{ Args: { "p_user": string }; Returns: {
              "model": string,"provider_key": string,"run_id": string,"timeout_ms": number
            }[]
                           },
"begin_identification":
{ Args: { "p_catch_id"?: string,"p_region_code"?: string,"p_user": string }; Returns: {
              "model": string,"provider_key": string,"run_id": string,"timeout_ms": number
            }[]
                           },
"block_author":
{ Args: { "p_id": string,"p_kind": string }; Returns: undefined
                           },
"block_group_member":
{ Args: { "p_group": string,"p_member": string }; Returns: undefined
                           },
"cancel_claim":
{ Args: { "p_claim": string }; Returns: undefined
                           },
"cancel_group_payment":
{ Args: { "p_payment": string }; Returns: undefined
                           },
"cancel_group_trip":
{ Args: { "p_trip": string,"p_version": number }; Returns: undefined
                           },
"cancel_order":
{ Args: { "p_order": string }; Returns: undefined
                           },
"claim_offer":
{ Args: { "p_offer": string }; Returns: {
              "claim_id": string,"code": string,"expires_at": string
            }[]
                           },
"claim_push_batch":
{ Args: { "p_limit"?: number }; Returns: {
              "category": string,"count": number,"id": string,"kind": string,"locale": string,"payload": Json,"subject": string,"tokens": Json
            }[]
                           },
"close_group_ledger":
{ Args: { "p_group": string,"p_trip": string,"p_version": number }; Returns: undefined
                           },
"close_ticket":
{ Args: { "p_ticket_id": string }; Returns: undefined
                           },
"club_details":
{ Args: { "p_club": string }; Returns: {
              "about": string,"contact": string,"id": string,"members": number,"name": string,"region_code": string,"role": string,"slug": string,"state": string,"state_reason": string
            }[]
                           },
"club_events":
{ Args: { "p_club": string }; Returns: {
              "accepted": number,"ends_at": string,"id": string,"max_entries": number,"members_only": boolean,"pending": number,"region_code": string,"registrations": number,"scoring": string,"species_slugs": (string)[],"sponsor_name": string,"starts_at": string,"state": string,"texts": Json,"title": string,"water_types": (string)[]
            }[]
                           },
"club_member_list":
{ Args: { "p_club": string }; Returns: {
              "display_name": string,"is_me": boolean,"joined_at": string,"role": string,"user_id": string
            }[]
                           },
"complete_checklist":
{ Args: { "p_session_id": string }; Returns: string
                           },
"confirm_catch_photo":
{ Args: { "p_media_id": string }; Returns: string
                           },
"confirm_group_payment":
{ Args: { "p_payment": string }; Returns: undefined
                           },
"create_club_invite":
{ Args: { "p_club": string }; Returns: string
                           },
"create_fishing_group":
{ Args: { "p_about"?: string,"p_client_key": string,"p_currency": string,"p_my_name": string,"p_name": string }; Returns: string
                           },
"create_fishing_group_invite":
{ Args: { "p_group": string,"p_member"?: string }; Returns: {
              "code": string,"expires_at": string
            }[]
                           },
"create_group_expense":
{ Args: { "p_client_key": string,"p_data": Json,"p_group": string,"p_trip": string }; Returns: string
                           },
"create_group_trip":
{ Args: { "p_client_key": string,"p_ends_at": string,"p_group": string,"p_meeting_point"?: string,"p_members": (string)[],"p_name": string,"p_notes"?: string,"p_starts_at": string,"p_time_zone": string }; Returns: string
                           },
"create_shop_invite":
{ Args: { "p_role": string,"p_shop": string }; Returns: string
                           },
"delete_catch":
{ Args: { "p_id": string }; Returns: undefined
                           },
"delete_checklist":
{ Args: { "p_session_id": string }; Returns: undefined
                           },
"delete_comment":
{ Args: { "p_id": string }; Returns: undefined
                           },
"delete_gear_item":
{ Args: { "p_id": string }; Returns: undefined
                           },
"delete_gear_maintenance":
{ Args: { "p_id": string }; Returns: undefined
                           },
"delete_group_expense":
{ Args: { "p_expense": string,"p_version": number }; Returns: undefined
                           },
"delete_group_split":
{ Args: { "p_group": string,"p_split": string }; Returns: undefined
                           },
"delete_group_trip_item":
{ Args: { "p_item": string,"p_trip": string }; Returns: undefined
                           },
"delete_post":
{ Args: { "p_id": string }; Returns: undefined
                           },
"delete_private_spot":
{ Args: { "p_id": string }; Returns: undefined
                           },
"delete_trip":
{ Args: { "p_id": string }; Returns: undefined
                           },
"dispute_group_payment":
{ Args: { "p_payment": string,"p_reason": string }; Returns: undefined
                           },
"entry_photo_sources":
{ Args: { "p_entry": string }; Returns: {
              "media_id": string,"mime_type": string,"object_path": string
            }[]
                           },
"event_ranking_preview":
{ Args: { "p_event": string }; Returns: {
              "catches": number,"display_name": string,"rank": number,"score": number
            }[]
                           },
"event_results":
{ Args: { "p_event": string }; Returns: {
              "catches": number,"display_name": string,"is_me": boolean,"rank": number,"score": number
            }[]
                           },
"event_review_queue":
{ Args: { "p_event": string }; Returns: {
              "caught_at": string,"edited_at": string,"entrant_name": string,"flag_duplicate": boolean,"flag_late_log": boolean,"flag_outside": boolean,"id": string,"is_mine": boolean,"length_mm": number,"photos": number,"review_reason": string,"review_state": string,"species_name": string,"submitted_at": string,"weight_g": number
            }[]
                           },
"expire_orders":
{ Args: { "p_limit"?: number }; Returns: number
                           },
"export_my_data":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"finish_gear_scan":
{ Args: { "p_error_code"?: string,"p_latency_ms"?: number,"p_result"?: Json,"p_run_id": string,"p_status": string }; Returns: Json
                           },
"finish_identification":
{ Args: { "p_candidates"?: Json,"p_error_code"?: string,"p_latency_ms"?: number,"p_run_id": string,"p_status": string }; Returns: undefined
                           },
"finish_push":
{ Args: { "p_dead_tokens": (string)[],"p_failed": (string)[],"p_sent": (string)[] }; Returns: undefined
                           },
"flag_group_expense":
{ Args: { "p_expense": string,"p_reason": string }; Returns: string
                           },
"follow_author":
{ Args: { "p_on": boolean,"p_post_id": string }; Returns: undefined
                           },
"get_advisories":
{ Args: { "p_locale"?: string,"p_region_code"?: string }; Returns: {
              "body": string,"ends_at": string,"id": string,"region_code": string,"region_name": string,"severity": string,"starts_at": string,"title": string
            }[]
                           },
"get_article":
{ Args: { "p_locale"?: string,"p_slug": string }; Returns: {
              "body": string,"languages": (string)[],"locale": string,"published_at": string,"slug": string,"summary": string,"title": string,"topic": string,"updated_at": string
            }[]
                           },
"get_comments":
{ Args: { "p_post_id": string }; Returns: {
              "author_name": string,"body": string,"created_at": string,"id": string,"is_mine": boolean
            }[]
                           },
"get_config":
{ Args: Record<PropertyKey, never>; Returns: {
              "key": string,"value": Json
            }[]
                           },
"get_feed":
{ Args: { "p_before"?: string,"p_following"?: boolean,"p_limit"?: number,"p_locale"?: string,"p_post_id"?: string,"p_region_code"?: string,"p_species_slug"?: string,"p_water_type"?: string }; Returns: {
              "author_name": string,"body": string,"caught_on": string,"comments": number,"created_at": string,"district_code": string,"district_name": string,"following": boolean,"id": string,"is_mine": boolean,"kind": string,"length_mm": number,"liked": boolean,"likes": number,"photos": (string)[],"released": boolean,"species_name": string,"species_slug": string,"water_type": string,"weight_g": number
            }[]
                           },
"get_fishing_group":
{ Args: { "p_group": string }; Returns: Json
                           },
"get_flags":
{ Args: { "p_app_version"?: string,"p_region_code"?: string }; Returns: {
              "enabled": boolean,"key": string
            }[]
                           },
"get_group_history":
{ Args: { "p_before"?: number,"p_group": string,"p_trip"?: string }; Returns: {
              "action": string,"actor": string,"at": string,"detail": Json,"id": number
            }[]
                           },
"get_group_ledger":
{ Args: { "p_group": string,"p_trip"?: string }; Returns: Json
                           },
"get_group_trip_items":
{ Args: { "p_trip": string }; Returns: {
              "done": boolean,"id": string,"label": string,"member_id": string
            }[]
                           },
"get_shared_catch":
{ Args: { "p_locale"?: string,"p_token": string }; Returns: {
              "caught_on": string,"common_name": string,"district": string,"length_mm": number,"local_name": string,"released": boolean,"scientific_name": string,"species_slug": string,"weight_g": number
            }[]
                           },
"get_shop":
{ Args: { "p_locale"?: string,"p_slug": string }; Returns: {
              "about": string,"address": string,"delivery": boolean,"district_code": string,"district_name": string,"hours": string,"name": string,"phone": string,"pickup": boolean,"slug": string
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
"join_club":
{ Args: { "p_slug": string }; Returns: string
                           },
"join_fishing_group":
{ Args: { "p_code": string,"p_my_name": string }; Returns: string
                           },
"leave_fishing_group":
{ Args: { "p_group": string }; Returns: undefined
                           },
"list_articles":
{ Args: { "p_limit"?: number,"p_locale"?: string,"p_topic"?: string }; Returns: {
              "locale": string,"published_at": string,"slug": string,"summary": string,"title": string,"topic": string
            }[]
                           },
"list_clubs":
{ Args: { "p_locale"?: string,"p_region_code"?: string }; Returns: {
              "about": string,"district_code": string,"district_name": string,"is_member": boolean,"members": number,"name": string,"slug": string
            }[]
                           },
"list_events":
{ Args: { "p_club_slug"?: string,"p_event_id"?: string,"p_locale"?: string,"p_region_code"?: string }; Returns: {
              "club_name": string,"club_slug": string,"district_code": string,"district_name": string,"ends_at": string,"id": string,"max_entries": number,"members_only": boolean,"registered": boolean,"registrations": number,"rules": string,"scoring": string,"species_names": (string)[],"sponsor_name": string,"starts_at": string,"state": string,"submit_until": string,"text_locale": string,"title": string,"water_types": (string)[]
            }[]
                           },
"list_my_catch_details":
{ Args: { "p_since"?: string }; Returns: {
              "air_temp_c": number,"client_uuid": string,"depth_m": number,"hook_size": string,"technique": string,"tide_state": string,"version": number,"water_temp_c": number,"wave_m": number,"weather_code": number,"wind_dir_deg": number,"wind_kmh": number
            }[]
                           },
"list_my_catches":
{ Args: { "p_locale"?: string,"p_since"?: string }; Returns: {
              "bait": string,"caught_at": string,"client_uuid": string,"deleted": boolean,"id": string,"lat": number,"length_mm": number,"lng": number,"locality_code": string,"photo_count": number,"released": boolean,"species_name": string,"species_note": string,"species_slug": string,"spot_id": string,"story": string,"trip_id": string,"updated_at": string,"version": number,"water_type": string,"weight_g": number
            }[]
                           },
"list_my_spots":
{ Args: { "p_since"?: string }; Returns: {
              "client_uuid": string,"deleted": boolean,"id": string,"label": string,"lat": number,"lng": number,"notes": string,"public_locality_id": string,"updated_at": string,"version": number,"water_type": string
            }[]
                           },
"list_my_trips":
{ Args: { "p_since"?: string }; Returns: {
              "catch_count": number,"client_uuid": string,"deleted": boolean,"ended_at": string,"id": string,"notes": string,"spot_id": string,"started_at": string,"updated_at": string,"version": number,"zero_catch": boolean
            }[]
                           },
"list_offers":
{ Args: { "p_locale"?: string,"p_offer_id"?: string,"p_region_code"?: string,"p_shop_slug"?: string }; Returns: {
              "details": string,"district_code": string,"district_name": string,"ends_at": string,"fulfilment": string,"id": string,"original_price": number,"price": number,"shop_name": string,"shop_slug": string,"sold_out": boolean,"sponsored": boolean,"starts_at": string,"stock": string,"terms": string,"text_locale": string,"title": string
            }[]
                           },
"list_products":
{ Args: { "p_locale"?: string,"p_product_id"?: string,"p_shop_slug"?: string }; Returns: {
              "delivery": boolean,"description": string,"id": string,"name": string,"pickup": boolean,"shop_id": string,"shop_name": string,"shop_slug": string,"text_locale": string,"variants": Json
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
"list_regulations":
{ Args: { "p_category"?: string,"p_locale"?: string,"p_region_code"?: string }; Returns: {
              "acknowledged": boolean,"body": string,"category": string,"effective_from": string,"effective_until": string,"highlight": boolean,"id": string,"in_force": boolean,"indicative": boolean,"is_new": boolean,"region_code": string,"region_name": string,"species_name": string,"species_slug": string,"title": string
            }[]
                           },
"list_shops":
{ Args: { "p_locale"?: string,"p_region_code"?: string }; Returns: {
              "about": string,"address": string,"delivery": boolean,"district_code": string,"district_name": string,"hours": string,"live_offers": number,"name": string,"pickup": boolean,"slug": string
            }[]
                           },
"list_species":
{ Args: { "p_habitat"?: string,"p_locale"?: string,"p_query"?: string,"p_region_code"?: string }; Returns: {
              "common_name": string,"conservation": string,"habitat": string,"id": string,"malayalam_name": string,"origin": string,"release_advised": boolean,"scientific_name": string,"slug": string
            }[]
                           },
"locate_district":
{ Args: { "p_lat": number,"p_lng": number,"p_locale"?: string }; Returns: {
              "code": string,"name": string,"time_zone": string
            }[]
                           },
"log_line_change":
{ Args: { "p_gear_item_id": string,"p_line_brand"?: string,"p_line_strength_lb"?: number,"p_line_type": string,"p_spooled_at"?: string }; Returns: string
                           },
"mark_gear_maintenance_done":
{ Args: { "p_done_at"?: string,"p_id": string }; Returns: undefined
                           },
"mark_notifications_read":
{ Args: { "p_ids"?: (string)[] }; Returns: number
                           },
"my_blocks":
{ Args: Record<PropertyKey, never>; Returns: {
              "created_at": string,"display_name": string,"id": string
            }[]
                           },
"my_claims":
{ Args: { "p_locale"?: string }; Returns: {
              "code_hint": string,"created_at": string,"expires_at": string,"id": string,"offer_id": string,"redeemed_at": string,"shop_name": string,"shop_slug": string,"state": string,"title": string
            }[]
                           },
"my_clubs":
{ Args: Record<PropertyKey, never>; Returns: {
              "id": string,"name": string,"region_code": string,"role": string,"slug": string,"state": string,"state_reason": string
            }[]
                           },
"my_collection":
{ Args: { "p_locale"?: string,"p_region_code"?: string }; Returns: Json
                           },
"my_diary_stats":
{ Args: { "p_from"?: string,"p_locale"?: string,"p_time_zone"?: string }; Returns: Json
                           },
"my_entries":
{ Args: { "p_event"?: string,"p_locale"?: string }; Returns: {
              "catch_id": string,"caught_at": string,"event_id": string,"id": string,"length_mm": number,"review_reason": string,"review_state": string,"species_name": string,"submitted_at": string,"weight_g": number
            }[]
                           },
"my_fishing_groups":
{ Args: Record<PropertyKey, never>; Returns: {
              "currency": string,"id": string,"members": number,"name": string,"role": string,"state": string
            }[]
                           },
"my_gear_summary":
{ Args: Record<PropertyKey, never>; Returns: {
              "brand": string,"category": string,"created_at": string,"due_soon_count": number,"id": string,"line": Json,"maintenance_count": number,"model": string,"name": string,"next_due_at": string,"notes": string,"overdue_count": number,"photo_url": string,"price_paid": number,"purchased_at": string,"series": string,"specs": Json,"status": string,"updated_at": string
            }[]
                           },
"my_gear_upkeep":
{ Args: Record<PropertyKey, never>; Returns: {
              "category": string,"days_left": number,"days_since": number,"due_at": string,"gear_item_id": string,"gear_name": string,"health_pct": number,"id": string,"interval_days": number,"interval_sessions": number,"kind": string,"last_done_at": string,"sessions_left": number,"sessions_since": number,"status": string,"task": string
            }[]
                           },
"my_group_balances":
{ Args: { "p_group": string }; Returns: {
              "currency": string,"decimals": number,"my_net": number,"state": string,"total": number,"trip_id": string
            }[]
                           },
"my_identification":
{ Args: { "p_locale"?: string,"p_run_id": string }; Returns: {
              "common_name": string,"confidence": number,"malayalam_name": string,"scientific_name": string,"slug": string,"status": string
            }[]
                           },
"my_moderation_notices":
{ Args: Record<PropertyKey, never>; Returns: {
              "action_id": string,"appeal_state": string,"can_appeal": boolean,"decided_at": string,"excerpt": string,"reason": string,"target_kind": string
            }[]
                           },
"my_notification_prefs":
{ Args: Record<PropertyKey, never>; Returns: {
              "category": string,"enabled": boolean
            }[]
                           },
"my_notifications":
{ Args: { "p_limit"?: number }; Returns: {
              "category": string,"count": number,"created_at": string,"event_id": string,"id": string,"kind": string,"payload": Json,"post_id": string,"read": boolean,"subject": string,"ticket_id": string
            }[]
                           },
"my_open_past_ledgers":
{ Args: Record<PropertyKey, never>; Returns: {
              "currency": string,"decimals": number,"group_id": string,"group_name": string,"my_net": number,"trip_id": string,"trip_name": string
            }[]
                           },
"my_orders":
{ Args: { "p_order"?: string }; Returns: Json[]
                           },
"my_post_photo_paths":
{ Args: Record<PropertyKey, never>; Returns: (string)[]
                           },
"my_posts":
{ Args: { "p_locale"?: string }; Returns: {
              "body": string,"catch_id": string,"created_at": string,"id": string,"kind": string,"moderation_state": string
            }[]
                           },
"my_records":
{ Args: { "p_locale"?: string }; Returns: Json
                           },
"my_shops":
{ Args: Record<PropertyKey, never>; Returns: {
              "created_at": string,"id": string,"name": string,"region_code": string,"role": string,"slug": string,"state": string,"state_reason": string
            }[]
                           },
"my_ticket_messages":
{ Args: { "p_ticket_id": string }; Returns: {
              "body": string,"created_at": string,"from_staff": boolean,"id": string
            }[]
                           },
"my_tickets":
{ Args: Record<PropertyKey, never>; Returns: {
              "category": string,"created_at": string,"id": string,"state": string,"subject": string,"updated_at": string
            }[]
                           },
"open_ticket":
{ Args: { "p_body": string,"p_category": string,"p_subject": string }; Returns: string
                           },
"place_order":
{ Args: { "p_client_key": string,"p_items": Json,"p_shop": string }; Returns: {
              "currency": string,"expires_at": string,"order_id": string,"ref": string,"total_minor": number
            }[]
                           },
"post_photo_readable":
{ Args: { "p_path": string }; Returns: boolean
                           },
"post_photo_sources":
{ Args: { "p_post_id": string }; Returns: {
              "media_id": string,"mime_type": string,"object_path": string
            }[]
                           },
"prepare_account_deletion":
{ Args: { "p_confirm": string }; Returns: (string)[]
                           },
"preview_fishing_group_invite":
{ Args: { "p_code": string }; Returns: {
              "already_member": boolean,"group_id": string,"group_name": string,"members": number,"place_name": string
            }[]
                           },
"preview_group_split":
{ Args: { "p_amount": number,"p_method": string,"p_splits": Json }; Returns: {
              "amount_minor": number,"member_id": string
            }[]
                           },
"publish_catch":
{ Args: { "p_body"?: string,"p_catch_id": string,"p_locale"?: string,"p_region_code"?: string }; Returns: string
                           },
"publish_results":
{ Args: { "p_event": string }; Returns: number
                           },
"publish_story":
{ Args: { "p_body": string,"p_locale"?: string,"p_region_code": string,"p_species_slug"?: string,"p_water_type"?: string }; Returns: string
                           },
"queue_event_reminders":
{ Args: { "p_now"?: string }; Returns: number
                           },
"queue_gear_reminders":
{ Args: Record<PropertyKey, never>; Returns: number
                           },
"queue_tide_alerts":
{ Args: { "p_day": string,"p_end": string,"p_lat": number,"p_lng": number,"p_start": string }; Returns: number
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
"record_group_payment":
{ Args: { "p_amount": number,"p_client_key": string,"p_item": string,"p_method": string,"p_note"?: string,"p_paid_on": string }; Returns: string
                           },
"record_offer_click":
{ Args: { "p_offer": string }; Returns: undefined
                           },
"redeem_claim":
{ Args: { "p_code": string,"p_purchase_amount"?: number,"p_shop": string }; Returns: {
              "claim_id": string,"ok": boolean,"purchase_amount": number,"redeemed_at": string,"title": string
            }[]
                           },
"register_catch_photo":
{ Args: { "p_byte_size"?: number,"p_catch_id": string,"p_checksum"?: string,"p_client_uuid": string,"p_mime_type": string }; Returns: {
              "id": string,"object_path": string,"upload_state": string
            }[]
                           },
"register_device_token":
{ Args: { "p_platform": string,"p_token": string }; Returns: undefined
                           },
"register_event":
{ Args: { "p_event": string }; Returns: undefined
                           },
"reissue_claim_code":
{ Args: { "p_claim": string }; Returns: string
                           },
"remove_group_member":
{ Args: { "p_group": string,"p_member": string }; Returns: undefined
                           },
"rename_group_member":
{ Args: { "p_group": string,"p_member": string,"p_name": string }; Returns: undefined
                           },
"reopen_group_ledger":
{ Args: { "p_group": string,"p_reason": string,"p_trip": string }; Returns: undefined
                           },
"reply_ticket":
{ Args: { "p_body": string,"p_ticket_id": string }; Returns: undefined
                           },
"report_content":
{ Args: { "p_id": string,"p_kind": string,"p_note"?: string,"p_reason": string }; Returns: undefined
                           },
"report_fishing_group":
{ Args: { "p_group": string,"p_note"?: string,"p_reason": string }; Returns: undefined
                           },
"resolve_species_suggestion":
{ Args: { "p_id": string,"p_reason": string,"p_species_slug"?: string,"p_state": string }; Returns: undefined
                           },
"reverse_group_payment":
{ Args: { "p_payment": string,"p_reason": string }; Returns: undefined
                           },
"review_entry":
{ Args: { "p_entry": string,"p_reason": string,"p_state": string }; Returns: undefined
                           },
"revoke_role":
{ Args: { "p_reason": string,"p_role": string,"p_user": string }; Returns: undefined
                           },
"save_catch":
{ Args: { "p_bait"?: string,"p_base_version"?: number,"p_caught_at": string,"p_client_uuid": string,"p_lat"?: number,"p_length_mm"?: number,"p_lng"?: number,"p_released"?: boolean,"p_species_note"?: string,"p_species_slug"?: string,"p_spot_id"?: string,"p_story"?: string,"p_trip_id"?: string,"p_water_type"?: string,"p_weight_g"?: number }; Returns: {
              "id": string,"public_locality_id": string,"version": number
            }[]
                           },
"save_catch_details":
{ Args: { "p_air_temp_c"?: number,"p_base_version": number,"p_catch_id": string,"p_depth_m"?: number,"p_hook_size"?: string,"p_technique"?: string,"p_tide_state"?: string,"p_water_temp_c"?: number,"p_wave_m"?: number,"p_weather_code"?: number,"p_wind_dir_deg"?: number,"p_wind_kmh"?: number }; Returns: number
                           },
"save_event":
{ Args: { "p_club": string,"p_ends_at": string,"p_event": string,"p_max_entries": number,"p_members_only": boolean,"p_region_code": string,"p_scoring": string,"p_species_slugs": (string)[],"p_sponsor_name": string,"p_starts_at": string,"p_texts": Json,"p_water_types": (string)[] }; Returns: string
                           },
"save_gear_item":
{ Args: { "p_brand"?: string,"p_category": string,"p_id"?: string,"p_model"?: string,"p_name": string,"p_notes"?: string,"p_photo_url"?: string,"p_price_paid"?: number,"p_purchased_at"?: string,"p_series"?: string,"p_specs"?: Json }; Returns: string
                           },
"save_gear_maintenance":
{ Args: { "p_gear_item_id": string,"p_id"?: string,"p_interval_days"?: number,"p_interval_sessions"?: number,"p_notes"?: string,"p_task": string }; Returns: string
                           },
"save_group_split":
{ Args: { "p_group": string,"p_method": string,"p_name": string,"p_splits": Json }; Returns: string
                           },
"save_group_trip_item":
{ Args: { "p_done": boolean,"p_item": string,"p_label": string,"p_member": string,"p_trip": string }; Returns: string
                           },
"save_offer":
{ Args: { "p_claim_days"?: number,"p_ends_at": string,"p_fulfilment": string,"p_max_claims": number,"p_offer": string,"p_original_price": number,"p_price": number,"p_shop": string,"p_sponsored": boolean,"p_starts_at": string,"p_stock": string,"p_texts": Json }; Returns: string
                           },
"save_private_spot":
{ Args: { "p_base_version"?: number,"p_client_uuid": string,"p_label": string,"p_lat": number,"p_lng": number,"p_notes"?: string,"p_water_type": string }; Returns: {
              "id": string,"public_locality_id": string,"version": number
            }[]
                           },
"save_product":
{ Args: { "p_delivery"?: boolean,"p_pickup"?: boolean,"p_product": string,"p_shop": string,"p_texts": Json }; Returns: string
                           },
"save_trip":
{ Args: { "p_base_version"?: number,"p_client_uuid": string,"p_ended_at"?: string,"p_notes"?: string,"p_spot_id"?: string,"p_started_at": string,"p_zero_catch"?: boolean }; Returns: {
              "id": string,"version": number
            }[]
                           },
"save_variant":
{ Args: { "p_active"?: boolean,"p_label": string,"p_price_minor": number,"p_product": string,"p_sku"?: string,"p_variant": string }; Returns: string
                           },
"set_ai_provider":
{ Args: { "p_day_limit_minor": number,"p_enabled": boolean,"p_key": string,"p_month_limit_minor": number,"p_reason": string }; Returns: undefined
                           },
"set_checklist_item":
{ Args: { "p_checked": boolean,"p_item_id": string,"p_session_id": string }; Returns: Json
                           },
"set_club_member":
{ Args: { "p_club": string,"p_role": string,"p_user": string }; Returns: undefined
                           },
"set_config_value":
{ Args: { "p_key": string,"p_reason": string,"p_value": Json }; Returns: undefined
                           },
"set_event_state":
{ Args: { "p_event": string,"p_state": string }; Returns: undefined
                           },
"set_fishing_group_archived":
{ Args: { "p_archived": boolean,"p_group": string }; Returns: undefined
                           },
"set_flag":
{ Args: { "p_description"?: string,"p_enabled": boolean,"p_key": string,"p_reason": string,"p_rules": Json }; Returns: undefined
                           },
"set_group_member_role":
{ Args: { "p_group": string,"p_member": string,"p_role": string }; Returns: undefined
                           },
"set_home_place":
{ Args: { "p_country_code": string,"p_lat": number,"p_lng": number,"p_name": string }; Returns: undefined
                           },
"set_notification_pref":
{ Args: { "p_category": string,"p_enabled": boolean }; Returns: undefined
                           },
"set_offer_state":
{ Args: { "p_offer": string,"p_state": string }; Returns: undefined
                           },
"set_order_state":
{ Args: { "p_note"?: string,"p_order": string,"p_state": string }; Returns: undefined
                           },
"set_place_state":
{ Args: { "p_reason": string,"p_slug": string,"p_state": string }; Returns: undefined
                           },
"set_product_state":
{ Args: { "p_product": string,"p_state": string }; Returns: undefined
                           },
"set_reaction":
{ Args: { "p_on": boolean,"p_post_id": string }; Returns: undefined
                           },
"set_shop_staff":
{ Args: { "p_role": string,"p_shop": string,"p_user": string }; Returns: undefined
                           },
"set_species_name":
{ Args: { "p_common_name": string,"p_description"?: string,"p_locale": string,"p_reason": string,"p_slug": string }; Returns: undefined
                           },
"set_species_review_state":
{ Args: { "p_reason": string,"p_slug": string,"p_state": string }; Returns: undefined
                           },
"settle_expense_flag":
{ Args: { "p_flag": string,"p_note"?: string }; Returns: undefined
                           },
"share_catch":
{ Args: { "p_catch_id": string }; Returns: string
                           },
"shop_dashboard":
{ Args: { "p_from": string,"p_shop": string,"p_to": string }; Returns: {
              "claims": number,"clicks": number,"offer_id": string,"purchase_total": number,"redemptions": number,"title": string,"verified_purchases": number
            }[]
                           },
"shop_details":
{ Args: { "p_shop": string }; Returns: {
              "about": string,"address": string,"delivery": boolean,"hours": string,"id": string,"name": string,"phone": string,"pickup": boolean,"region_code": string,"role": string,"slug": string,"state": string,"state_reason": string
            }[]
                           },
"shop_offers":
{ Args: { "p_shop": string }; Returns: {
              "claim_days": number,"claims": number,"ends_at": string,"fulfilment": string,"id": string,"max_claims": number,"original_price": number,"price": number,"redemptions": number,"sponsored": boolean,"starts_at": string,"state": string,"stock": string,"texts": Json,"title": string
            }[]
                           },
"shop_orders":
{ Args: { "p_shop": string,"p_state"?: string }; Returns: {
              "buyer_name": string,"created_at": string,"currency": string,"detail": Json,"expires_at": string,"id": string,"item_count": number,"ref": string,"state": string,"total_minor": number
            }[]
                           },
"shop_products":
{ Args: { "p_shop": string }; Returns: {
              "delivery": boolean,"id": string,"name": string,"pickup": boolean,"state": string,"texts": Json,"updated_at": string,"variants": Json
            }[]
                           },
"shop_redemptions":
{ Args: { "p_from": string,"p_shop": string,"p_to": string }; Returns: {
              "code_hint": string,"offer_title": string,"purchase_amount": number,"redeemed_at": string,"staff_name": string
            }[]
                           },
"shop_staff_list":
{ Args: { "p_shop": string }; Returns: {
              "added_at": string,"display_name": string,"is_me": boolean,"role": string,"user_id": string
            }[]
                           },
"start_checklist":
{ Args: { "p_template_id": string,"p_trip_note"?: string }; Returns: string
                           },
"store_conditions":
{ Args: { "p_cell": string,"p_payload": Json }; Returns: undefined
                           },
"submit_entry":
{ Args: { "p_catch": string,"p_event": string }; Returns: string
                           },
"suggest_species":
{ Args: { "p_locale": string,"p_name": string,"p_note"?: string,"p_scientific"?: string }; Returns: string
                           },
"tide_alert_cells":
{ Args: Record<PropertyKey, never>; Returns: {
              "lat": number,"lng": number,"members": number
            }[]
                           },
"unblock":
{ Args: { "p_block_id": string }; Returns: undefined
                           },
"unread_notifications":
{ Args: Record<PropertyKey, never>; Returns: number
                           },
"unregister_device_token":
{ Args: { "p_token": string }; Returns: undefined
                           },
"unshare_catch":
{ Args: { "p_catch_id": string }; Returns: undefined
                           },
"update_club":
{ Args: { "p_about": string,"p_club": string,"p_contact": string,"p_name": string,"p_region_code": string }; Returns: undefined
                           },
"update_fishing_group":
{ Args: { "p_about"?: string,"p_currency": string,"p_group": string,"p_name": string }; Returns: undefined
                           },
"update_group_expense":
{ Args: { "p_data": Json,"p_expense": string,"p_version": number }; Returns: number
                           },
"update_group_trip":
{ Args: { "p_ends_at": string,"p_meeting_point"?: string,"p_members": (string)[],"p_name": string,"p_notes"?: string,"p_starts_at": string,"p_time_zone": string,"p_trip": string,"p_version": number }; Returns: number
                           },
"update_shop":
{ Args: { "p_about": string,"p_address": string,"p_delivery": boolean,"p_hours": string,"p_name": string,"p_phone": string,"p_pickup": boolean,"p_region_code": string,"p_shop": string }; Returns: undefined
                           },
"withdraw_consent":
{ Args: { "p_type": string }; Returns: undefined
                           },
"withdraw_entry":
{ Args: { "p_entry": string }; Returns: undefined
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
