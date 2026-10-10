import type { RiderDocumentRequirement } from "./rider-document-requirement";
import type { VehicleType } from "./vehicle-type";

export function riderDocumentRequirements(vehicleType: VehicleType): RiderDocumentRequirement[] {
  const base: RiderDocumentRequirement[] = [
    { type: "PROFILE_PHOTO", required: true },
    { type: "NATIONAL_ID_FRONT", required: true },
    { type: "NATIONAL_ID_BACK", required: true },
    { type: "LICENSE_FRONT", required: true },
    { type: "LICENSE_BACK", required: true },
  ];
  if (vehicleType === "BICYCLE") return base;
  return [...base, { type: "VEHICLE_REGISTRATION", required: true }, { type: "INSURANCE", required: false }];
}
