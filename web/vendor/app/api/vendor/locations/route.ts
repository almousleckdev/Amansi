import { NextResponse } from "next/server";
import { apiFetch } from "@/lib/api/server";
import { apiErrorResponse } from "@/lib/api/route-helpers";
import { createLocationSchema } from "@/lib/validation/location-schema";

type LocationResponse = {
  id: string;
  name: string;
  latitude: number;
  longitude: number;
  status: string;
  deliveryRadiusMeters: number;
};

export async function GET() {
  try {
    const locations = await apiFetch<LocationResponse[]>("/api/v1/vendor/locations");
    return NextResponse.json(locations);
  } catch (error) {
    return apiErrorResponse(error);
  }
}

export async function POST(request: Request) {
  const body = await request.json().catch(() => null);
  const parsed = createLocationSchema.safeParse(body);
  if (!parsed.success) {
    return NextResponse.json({ status: 400, detail: "A valid location name and map position are required." }, { status: 400 });
  }

  try {
    const location = await apiFetch<LocationResponse>("/api/v1/vendor/locations", {
      method: "POST",
      body: parsed.data,
    });
    return NextResponse.json(location, { status: 201 });
  } catch (error) {
    return apiErrorResponse(error);
  }
}
