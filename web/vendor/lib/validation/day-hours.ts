import { z } from "zod";
import { dayHoursSchema } from "./registration-schema";

export type DayHours = z.infer<typeof dayHoursSchema>;
