import { CONTACT_EMAIL, CONTACT_PHONE_E164 } from "@/lib/config/contact";
import { SITE_URL } from "@/lib/config/site";

export function OrganizationJsonLd({ description }: { description: string }) {
  const data = {
    "@context": "https://schema.org",
    "@type": "Organization",
    name: "Naddina",
    url: SITE_URL,
    logo: `${SITE_URL}/brand/logo.png`,
    description,
    email: CONTACT_EMAIL,
    telephone: CONTACT_PHONE_E164,
    areaServed: "ML",
  };
  return <script type="application/ld+json" dangerouslySetInnerHTML={{ __html: JSON.stringify(data) }} />;
}
