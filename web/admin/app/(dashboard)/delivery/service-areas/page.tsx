import { RequirePermission } from "@/components/navigation/require-permission";
import { ServiceAreasPage } from "@/components/service-areas/service-areas-page";

export default function Page() {
  return (
    <RequirePermission permission="BUSINESS_READ">
      <ServiceAreasPage />
    </RequirePermission>
  );
}
