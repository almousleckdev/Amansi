import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { BusinessImageUploader, MAX_IMAGE_BYTES } from "./business-image-uploader";

function setup(overrides: Partial<React.ComponentProps<typeof BusinessImageUploader>> = {}) {
  const onUpload = vi.fn();
  const onInvalid = vi.fn();
  const onRemove = vi.fn();
  render(
    <BusinessImageUploader
      label="cover image"
      variant="cover"
      imageUrl={null}
      placeholder={<span>No cover image</span>}
      canEdit
      pending={false}
      onUpload={onUpload}
      onInvalid={onInvalid}
      onRemove={onRemove}
      {...overrides}
    />,
  );
  return { onUpload, onInvalid, onRemove };
}

function pick(file: File) {
  fireEvent.change(screen.getByLabelText("Upload cover image"), { target: { files: [file] } });
}

describe("BusinessImageUploader", () => {
  it("shows the placeholder and an upload button when there is no image", () => {
    setup();
    expect(screen.getByText("No cover image")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Upload cover image" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Remove cover image" })).not.toBeInTheDocument();
  });

  it("shows the image with replace and remove actions when one exists", () => {
    setup({ imageUrl: "https://cdn/cover.jpg" });
    expect(screen.getByRole("img", { name: "cover image" })).toHaveAttribute("src", "https://cdn/cover.jpg");
    expect(screen.getByRole("button", { name: "Replace cover image" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Remove cover image" })).toBeInTheDocument();
  });

  it("hands a valid image to onUpload", () => {
    const { onUpload, onInvalid } = setup();
    const file = new File(["x"], "cover.webp", { type: "image/webp" });
    pick(file);
    expect(onUpload).toHaveBeenCalledWith(file);
    expect(onInvalid).not.toHaveBeenCalled();
  });

  it("rejects a file that is not a JPG, PNG or WebP image", () => {
    const { onUpload, onInvalid } = setup();
    pick(new File(["x"], "menu.pdf", { type: "application/pdf" }));
    expect(onUpload).not.toHaveBeenCalled();
    expect(onInvalid).toHaveBeenCalledWith("The cover image must be a JPG, PNG or WebP image.");
  });

  it("rejects an image larger than 10MB", () => {
    const { onUpload, onInvalid } = setup();
    const big = new File(["x"], "big.jpg", { type: "image/jpeg" });
    Object.defineProperty(big, "size", { value: MAX_IMAGE_BYTES + 1 });
    pick(big);
    expect(onUpload).not.toHaveBeenCalled();
    expect(onInvalid).toHaveBeenCalledWith("The cover image must be 10MB or smaller.");
  });

  it("calls onRemove from the remove button", () => {
    const { onRemove } = setup({ imageUrl: "https://cdn/cover.jpg" });
    fireEvent.click(screen.getByRole("button", { name: "Remove cover image" }));
    expect(onRemove).toHaveBeenCalledTimes(1);
  });

  it("offers no remove action for an image that cannot be removed", () => {
    setup({ imageUrl: "https://cdn/logo.png", label: "logo", variant: "logo", onRemove: undefined });
    expect(screen.queryByRole("button", { name: "Remove logo" })).not.toBeInTheDocument();
  });

  it("hides every action when the user cannot edit", () => {
    setup({ imageUrl: "https://cdn/cover.jpg", canEdit: false });
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
  });

  it("disables the actions while a change is pending", () => {
    setup({ imageUrl: "https://cdn/cover.jpg", pending: true });
    expect(screen.getByRole("button", { name: "Replace cover image" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Remove cover image" })).toBeDisabled();
  });
});
