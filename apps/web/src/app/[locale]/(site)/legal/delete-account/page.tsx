import { LegalDocument, legalMetadata } from "../legal-document";

export function generateMetadata() {
  return legalMetadata("deletion");
}

/** Public account-deletion page that Google Play asks for. */
export default function DeleteAccountPage() {
  return <LegalDocument doc="deletion" />;
}
