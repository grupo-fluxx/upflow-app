export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.4"
  }
  public: {
    Tables: {
      achievements: {
        Row: {
          created_at: string
          criteria_type: string
          criteria_value: number
          description: string | null
          emoji: string | null
          id: string
          key: string
          title: string
          updated_at: string
        }
        Insert: {
          created_at?: string
          criteria_type: string
          criteria_value: number
          description?: string | null
          emoji?: string | null
          id?: string
          key: string
          title: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          criteria_type?: string
          criteria_value?: number
          description?: string | null
          emoji?: string | null
          id?: string
          key?: string
          title?: string
          updated_at?: string
        }
        Relationships: []
      }
      product_impressions: {
        Row: {
          clicked_at: string | null
          context: string
          dismissed_at: string | null
          id: string
          product_id: string
          shown_at: string
          user_id: string
        }
        Insert: {
          clicked_at?: string | null
          context: string
          dismissed_at?: string | null
          id?: string
          product_id: string
          shown_at?: string
          user_id: string
        }
        Update: {
          clicked_at?: string | null
          context?: string
          dismissed_at?: string | null
          id?: string
          product_id?: string
          shown_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "product_impressions_product_id_fkey"
            columns: ["product_id"]
            isOneToOne: false
            referencedRelation: "products"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "product_impressions_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      products: {
        Row: {
          category: string | null
          created_at: string
          description: string | null
          external_url: string | null
          id: string
          image_url: string | null
          is_active: boolean
          price: string | null
          sort_order: number
          title: string
          trigger_contexts: string[]
          updated_at: string
        }
        Insert: {
          category?: string | null
          created_at?: string
          description?: string | null
          external_url?: string | null
          id?: string
          image_url?: string | null
          is_active?: boolean
          price?: string | null
          sort_order?: number
          title: string
          trigger_contexts?: string[]
          updated_at?: string
        }
        Update: {
          category?: string | null
          created_at?: string
          description?: string | null
          external_url?: string | null
          id?: string
          image_url?: string | null
          is_active?: boolean
          price?: string | null
          sort_order?: number
          title?: string
          trigger_contexts?: string[]
          updated_at?: string
        }
        Relationships: []
      }
      profiles: {
        Row: {
          avatar_url: string | null
          consent_accepted_at: string | null
          created_at: string
          email: string | null
          id: string
          life_context: string[] | null
          meditation_experience: string | null
          name: string | null
          notification_enabled: boolean
          notification_time: string | null
          onboarding_completed: boolean
          preferred_time: string | null
          primary_goal: string | null
          session_duration: number | null
          subscription_status: string
          terms_version: string | null
          updated_at: string
        }
        Insert: {
          avatar_url?: string | null
          consent_accepted_at?: string | null
          created_at?: string
          email?: string | null
          id: string
          life_context?: string[] | null
          meditation_experience?: string | null
          name?: string | null
          notification_enabled?: boolean
          notification_time?: string | null
          onboarding_completed?: boolean
          preferred_time?: string | null
          primary_goal?: string | null
          session_duration?: number | null
          subscription_status?: string
          terms_version?: string | null
          updated_at?: string
        }
        Update: {
          avatar_url?: string | null
          consent_accepted_at?: string | null
          created_at?: string
          email?: string | null
          id?: string
          life_context?: string[] | null
          meditation_experience?: string | null
          name?: string | null
          notification_enabled?: boolean
          notification_time?: string | null
          onboarding_completed?: boolean
          preferred_time?: string | null
          primary_goal?: string | null
          session_duration?: number | null
          subscription_status?: string
          terms_version?: string | null
          updated_at?: string
        }
        Relationships: []
      }
      program_reviews: {
        Row: {
          comment: string | null
          created_at: string
          id: string
          program_id: string
          rating: number
          user_id: string
        }
        Insert: {
          comment?: string | null
          created_at?: string
          id?: string
          program_id: string
          rating: number
          user_id: string
        }
        Update: {
          comment?: string | null
          created_at?: string
          id?: string
          program_id?: string
          rating?: number
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "program_reviews_program_id_fkey"
            columns: ["program_id"]
            isOneToOne: false
            referencedRelation: "programs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "program_reviews_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      program_sessions: {
        Row: {
          day_number: number
          id: string
          is_bonus: boolean
          program_id: string
          session_id: string
          sort_order: number
        }
        Insert: {
          day_number: number
          id?: string
          is_bonus?: boolean
          program_id: string
          session_id: string
          sort_order?: number
        }
        Update: {
          day_number?: number
          id?: string
          is_bonus?: boolean
          program_id?: string
          session_id?: string
          sort_order?: number
        }
        Relationships: [
          {
            foreignKeyName: "program_sessions_program_id_fkey"
            columns: ["program_id"]
            isOneToOne: false
            referencedRelation: "programs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "program_sessions_session_id_fkey"
            columns: ["session_id"]
            isOneToOne: false
            referencedRelation: "sessions"
            referencedColumns: ["id"]
          },
        ]
      }
      programs: {
        Row: {
          access_type: string
          author_avatar_url: string | null
          author_bio: string | null
          author_name: string | null
          category: string | null
          cover_url: string | null
          created_at: string
          description: string | null
          difficulty: string | null
          duration_days: number
          hotmart_product_id: string | null
          id: string
          is_featured: boolean
          method_pillar: string | null
          price: number | null
          science_note: string | null
          sort_order: number
          subtitle: string | null
          tags: string[]
          thumbnail_url: string | null
          title: string
          total_sessions: number | null
          updated_at: string
        }
        Insert: {
          access_type?: string
          author_avatar_url?: string | null
          author_bio?: string | null
          author_name?: string | null
          category?: string | null
          cover_url?: string | null
          created_at?: string
          description?: string | null
          difficulty?: string | null
          duration_days?: number
          hotmart_product_id?: string | null
          id?: string
          is_featured?: boolean
          method_pillar?: string | null
          price?: number | null
          science_note?: string | null
          sort_order?: number
          subtitle?: string | null
          tags?: string[]
          thumbnail_url?: string | null
          title: string
          total_sessions?: number | null
          updated_at?: string
        }
        Update: {
          access_type?: string
          author_avatar_url?: string | null
          author_bio?: string | null
          author_name?: string | null
          category?: string | null
          cover_url?: string | null
          created_at?: string
          description?: string | null
          difficulty?: string | null
          duration_days?: number
          hotmart_product_id?: string | null
          id?: string
          is_featured?: boolean
          method_pillar?: string | null
          price?: number | null
          science_note?: string | null
          sort_order?: number
          subtitle?: string | null
          tags?: string[]
          thumbnail_url?: string | null
          title?: string
          total_sessions?: number | null
          updated_at?: string
        }
        Relationships: []
      }
      session_logs: {
        Row: {
          completed: boolean
          completed_at: string | null
          created_at: string
          duration_played: number
          id: string
          mood_after: number | null
          program_id: string | null
          progress_seconds: number
          session_id: string
          source: string | null
          started_at: string
          user_id: string
        }
        Insert: {
          completed?: boolean
          completed_at?: string | null
          created_at?: string
          duration_played?: number
          id?: string
          mood_after?: number | null
          program_id?: string | null
          progress_seconds?: number
          session_id: string
          source?: string | null
          started_at?: string
          user_id: string
        }
        Update: {
          completed?: boolean
          completed_at?: string | null
          created_at?: string
          duration_played?: number
          id?: string
          mood_after?: number | null
          program_id?: string | null
          progress_seconds?: number
          session_id?: string
          source?: string | null
          started_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "session_logs_program_id_fkey"
            columns: ["program_id"]
            isOneToOne: false
            referencedRelation: "programs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "session_logs_session_id_fkey"
            columns: ["session_id"]
            isOneToOne: false
            referencedRelation: "sessions"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "session_logs_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      sessions: {
        Row: {
          audio_url: string | null
          category: string | null
          created_at: string
          description: string | null
          difficulty: string | null
          duration_seconds: number
          id: string
          is_standalone: boolean
          narrator: string | null
          play_count: number
          science_note: string | null
          tags: string[]
          thumbnail_url: string | null
          title: string
          type: string
        }
        Insert: {
          audio_url?: string | null
          category?: string | null
          created_at?: string
          description?: string | null
          difficulty?: string | null
          duration_seconds: number
          id?: string
          is_standalone?: boolean
          narrator?: string | null
          play_count?: number
          science_note?: string | null
          tags?: string[]
          thumbnail_url?: string | null
          title: string
          type: string
        }
        Update: {
          audio_url?: string | null
          category?: string | null
          created_at?: string
          description?: string | null
          difficulty?: string | null
          duration_seconds?: number
          id?: string
          is_standalone?: boolean
          narrator?: string | null
          play_count?: number
          science_note?: string | null
          tags?: string[]
          thumbnail_url?: string | null
          title?: string
          type?: string
        }
        Relationships: []
      }
      sleep_logs: {
        Row: {
          created_at: string
          date: string
          id: string
          quality: number | null
          sleep_time: string | null
          user_id: string
          wake_time: string | null
        }
        Insert: {
          created_at?: string
          date: string
          id?: string
          quality?: number | null
          sleep_time?: string | null
          user_id: string
          wake_time?: string | null
        }
        Update: {
          created_at?: string
          date?: string
          id?: string
          quality?: number | null
          sleep_time?: string | null
          user_id?: string
          wake_time?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "sleep_logs_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      streaks: {
        Row: {
          current_streak: number
          id: string
          last_session_date: string | null
          longest_streak: number
          updated_at: string
          user_id: string
        }
        Insert: {
          current_streak?: number
          id?: string
          last_session_date?: string | null
          longest_streak?: number
          updated_at?: string
          user_id: string
        }
        Update: {
          current_streak?: number
          id?: string
          last_session_date?: string | null
          longest_streak?: number
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "streaks_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: true
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      user_achievements: {
        Row: {
          achievement_id: string
          id: string
          unlocked_at: string
          user_id: string
        }
        Insert: {
          achievement_id: string
          id?: string
          unlocked_at?: string
          user_id: string
        }
        Update: {
          achievement_id?: string
          id?: string
          unlocked_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_achievements_achievement_id_fkey"
            columns: ["achievement_id"]
            isOneToOne: false
            referencedRelation: "achievements"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_achievements_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      user_plans: {
        Row: {
          completed_at: string | null
          created_at: string
          current_day: number
          id: string
          plan_type: string
          sessions_order: Json
          started_at: string | null
          status: string
          updated_at: string
          user_id: string
        }
        Insert: {
          completed_at?: string | null
          created_at?: string
          current_day?: number
          id?: string
          plan_type?: string
          sessions_order?: Json
          started_at?: string | null
          status?: string
          updated_at?: string
          user_id: string
        }
        Update: {
          completed_at?: string | null
          created_at?: string
          current_day?: number
          id?: string
          plan_type?: string
          sessions_order?: Json
          started_at?: string | null
          status?: string
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_plans_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
      user_programs: {
        Row: {
          completed_at: string | null
          created_at: string
          current_day: number
          id: string
          program_id: string
          purchased_at: string | null
          started_at: string | null
          status: string
          updated_at: string
          user_id: string
        }
        Insert: {
          completed_at?: string | null
          created_at?: string
          current_day?: number
          id?: string
          program_id: string
          purchased_at?: string | null
          started_at?: string | null
          status?: string
          updated_at?: string
          user_id: string
        }
        Update: {
          completed_at?: string | null
          created_at?: string
          current_day?: number
          id?: string
          program_id?: string
          purchased_at?: string | null
          started_at?: string | null
          status?: string
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "user_programs_program_id_fkey"
            columns: ["program_id"]
            isOneToOne: false
            referencedRelation: "programs"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "user_programs_user_id_fkey"
            columns: ["user_id"]
            isOneToOne: false
            referencedRelation: "profiles"
            referencedColumns: ["id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      complete_session: {
        Args: {
          p_completed?: boolean
          p_completed_at?: string
          p_duration_played?: number
          p_mood_after?: number
          p_program_id?: string
          p_progress_seconds?: number
          p_session_id: string
          p_source?: string
          p_started_at?: string
        }
        Returns: string
      }
      get_mood_insights: { Args: never; Returns: Json }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">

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
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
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
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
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
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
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
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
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
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
