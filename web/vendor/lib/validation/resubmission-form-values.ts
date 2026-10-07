import { z } from "zod";
import { resubmissionSchema } from "./resubmission-schema";

export type ResubmissionFormValues = z.infer<typeof resubmissionSchema>;
