import { z } from "zod";
import { otpVerifySchema } from "./auth-schema";

export type OtpVerifyValues = z.infer<typeof otpVerifySchema>;
