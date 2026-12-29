import { useQuery } from "@tanstack/react-query";
import { DetailField, DetailSection } from "@/components/detail/detail-parts";
import { VendorDocument } from "@/components/vendors/vendor-documents";
import { arrivalProofKey, fetchArrivalProof } from "@/lib/deliveries/queries";

export function ArrivalProofSection({ deliveryId }: { deliveryId: string }) {
  const { data, isError } = useQuery({
    queryKey: arrivalProofKey(deliveryId),
    queryFn: () => fetchArrivalProof(deliveryId),
  });

  if (isError) return <p className="text-sm text-destructive">Could not load the arrival proof.</p>;
  if (!data) return null;

  return (
    <DetailSection title="Arrival with proof">
      <DetailField label="Confirmed" value={new Date(data.recordedAt).toLocaleString()} />
      <DetailField
        label="Phone's distance from the pin"
        value={data.distanceMeters === null ? "No position" : `${data.distanceMeters.toLocaleString()} m`}
      />
      <VendorDocument label="Photo" url={data.photoUrl} />
    </DetailSection>
  );
}
