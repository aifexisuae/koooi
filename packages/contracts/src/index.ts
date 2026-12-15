// Shared contracts. database.types.ts is generated from the local database:
//   npm run contracts:gen
// CI fails when it is out of date with supabase/migrations.
export type { Database, Json } from "./database.types";
import type { Database } from "./database.types";

type PublicSchema = Database["public"];

export type TableRow<T extends keyof PublicSchema["Tables"]> = PublicSchema["Tables"][T]["Row"];
export type FunctionArgs<F extends keyof PublicSchema["Functions"]> = PublicSchema["Functions"][F]["Args"];
export type FunctionReturns<F extends keyof PublicSchema["Functions"]> = PublicSchema["Functions"][F]["Returns"];

export const SUPPORTED_LOCALES = ["ml", "en", "hi", "ar"] as const;
export type SupportedLocale = (typeof SUPPORTED_LOCALES)[number];

export type {
  ConditionsCurrent,
  ConditionsDay,
  ConditionsHour,
  ConditionsMarine,
  ConditionsResponse,
  ConditionsTide,
  SwellData,
  WeekDay,
  WeekRating,
  WeekReason,
} from "./conditions";
export { FORECAST_DAYS } from "./conditions";
