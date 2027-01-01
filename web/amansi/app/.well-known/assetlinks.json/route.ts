import { androidAssetLinks } from "@/lib/app-links/android-asset-links";
import { ANDROID_APP_FINGERPRINTS } from "@/lib/config/site";

export function GET() {
  return Response.json(androidAssetLinks(ANDROID_APP_FINGERPRINTS));
}
