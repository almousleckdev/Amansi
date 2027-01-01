import { appleAppSiteAssociation } from "@/lib/app-links/apple-app-site-association";

export function GET() {
  return Response.json(appleAppSiteAssociation());
}
