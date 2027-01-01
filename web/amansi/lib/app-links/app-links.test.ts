import { describe, expect, it } from "vitest";
import { androidAssetLinks } from "./android-asset-links";
import { appleAppSiteAssociation } from "./apple-app-site-association";

const fingerprint = Array.from({ length: 32 }, () => "AB").join(":");

describe("the files that let phones open the app", () => {
  it("lets the iPhone app open table links only", () => {
    expect(appleAppSiteAssociation().applinks.details).toEqual([
      { appIDs: ["W855PN2FUT.com.amansi.user"], components: [{ "/": "/t/*" }] },
    ]);
  });

  it("names every Android signature that was configured", () => {
    const [statement] = androidAssetLinks(` ${fingerprint.toLowerCase()} , ${fingerprint}`);
    expect(statement.target.package_name).toBe("com.amansi.user");
    expect(statement.target.sha256_cert_fingerprints).toEqual([fingerprint, fingerprint]);
  });

  it.each(["", " , ", "AB:CD", "not a fingerprint"])("trusts no app when the signature is %j", (configured) => {
    expect(androidAssetLinks(configured)).toEqual([]);
  });
});
