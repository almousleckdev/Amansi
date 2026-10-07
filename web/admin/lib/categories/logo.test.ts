import { describe, expect, it } from "vitest";
import { MAX_LOGO_BYTES, logoProblem } from "./logo";

function file(type: string, size = 10): File {
  return new File([new Uint8Array(size)], "logo", { type });
}

describe("logoProblem", () => {
  it("asks for a logo when none is chosen", () => {
    expect(logoProblem(null)).toBe("Choose a logo.");
  });

  it("accepts JPG, PNG and WebP", () => {
    for (const type of ["image/jpeg", "image/png", "image/webp"]) expect(logoProblem(file(type))).toBeNull();
  });

  it("refuses other file types", () => {
    expect(logoProblem(file("application/pdf"))).toBe("The logo must be a JPG, PNG or WebP image.");
    expect(logoProblem(file("image/gif"))).toBe("The logo must be a JPG, PNG or WebP image.");
  });

  it("refuses a file above 5 MB", () => {
    expect(logoProblem(file("image/png", MAX_LOGO_BYTES + 1))).toBe("The logo must be smaller than 5 MB.");
    expect(logoProblem(file("image/png", MAX_LOGO_BYTES))).toBeNull();
  });
});
