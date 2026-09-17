import { SkeletonList } from "@amansi/ui-web";

export default function VendorHomePage() {
  return (
    <main className="min-h-full p-8">
      <h1 className="text-2xl font-semibold text-amansi-text">Amansi Vendor Panel</h1>
      <div className="mt-6 max-w-md">
        <SkeletonList items={5} />
      </div>
    </main>
  );
}
