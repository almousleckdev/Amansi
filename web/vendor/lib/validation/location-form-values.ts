import { z } from "zod";
import { locationFormSchema } from "./restaurant-schemas";

export type LocationFormValues = z.infer<typeof locationFormSchema>;
