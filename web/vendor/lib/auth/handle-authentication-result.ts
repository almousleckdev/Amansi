import "server-only";
import { setOnboardingCookie, setSessionCookies } from "@/lib/auth/session";

type VendorStaffAuthenticationResponse = {
  linkedToBusiness: boolean;
  accessToken: string | null;
  refreshToken: string | null;
  onboardingToken: string | null;
  staffAccountId: string | null;
};

export async function handleAuthenticationResult(
  result: VendorStaffAuthenticationResponse,
): Promise<{ linkedToBusiness: boolean }> {
  if (result.linkedToBusiness && result.accessToken && result.refreshToken) {
    await setSessionCookies({ accessToken: result.accessToken, refreshToken: result.refreshToken });
    return { linkedToBusiness: true };
  }

  if (result.onboardingToken) {
    await setOnboardingCookie(result.onboardingToken);
  }
  return { linkedToBusiness: false };
}
