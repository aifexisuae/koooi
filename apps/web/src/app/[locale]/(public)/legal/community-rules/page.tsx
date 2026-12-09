import { LegalDocument, legalMetadata } from "../legal-document";

export function generateMetadata() {
  return legalMetadata("community");
}

export default function CommunityRulesPage() {
  return <LegalDocument doc="community" />;
}
