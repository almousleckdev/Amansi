import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ResubmissionOption } from "./resubmission-option";

describe("ResubmissionOption", () => {
  it("explains that the applicant keeps their account while resubmission is allowed", () => {
    render(<ResubmissionOption id="allow" audience="driver" allow onChange={() => undefined} />);

    expect(screen.getByLabelText("Allow the driver to correct and resubmit")).toBeChecked();
    expect(screen.getByText(/They keep their account/)).toBeInTheDocument();
  });

  it("marks the decision as final when unchecked and reports the change", () => {
    const onChange = vi.fn();
    render(<ResubmissionOption id="allow" audience="vendor" allow={false} onChange={onChange} />);

    expect(screen.getByText(/Final decision/)).toBeInTheDocument();
    fireEvent.click(screen.getByLabelText("Allow the vendor to correct and resubmit"));
    expect(onChange).toHaveBeenCalledWith(true);
  });
});
