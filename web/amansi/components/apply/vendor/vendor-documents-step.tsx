"use client";

import { useWatch } from "react-hook-form";
import { FileDrop } from "../shared/file-drop";
import type { VendorStepProps } from "./vendor-step-props";

const LOGO_ACCEPT = "image/jpeg,image/png,image/webp";

export function VendorDocumentsStep({ copy, form }: VendorStepProps) {
  const { control, setValue, formState } = form;
  const { errors } = formState;
  const { documents } = copy.vendor;
  const { common } = copy;
  const certificate = useWatch({ control, name: "certificate" });
  const logo = useWatch({ control, name: "logo" });
  const ownerIdFront = useWatch({ control, name: "ownerIdFront" });
  const ownerIdBack = useWatch({ control, name: "ownerIdBack" });

  return (
    <section className="space-y-6">
      <FileDrop
        id="certificate"
        label={documents.certificate}
        file={certificate}
        hint={common.uploadHint}
        common={common}
        error={errors.certificate?.message}
        onChange={(file) => setValue("certificate", file as File, { shouldValidate: true })}
      />
      <FileDrop
        id="logo"
        label={documents.logo}
        file={logo}
        accept={LOGO_ACCEPT}
        hint={common.imageHint}
        common={common}
        error={errors.logo?.message}
        onChange={(file) => setValue("logo", file, { shouldValidate: true })}
      />
      <div className="grid gap-6 sm:grid-cols-2">
        <FileDrop
          id="ownerIdFront"
          label={documents.idFront}
          file={ownerIdFront}
          hint={common.uploadHint}
          common={common}
          error={errors.ownerIdFront?.message}
          onChange={(file) => setValue("ownerIdFront", file as File, { shouldValidate: true })}
        />
        <FileDrop
          id="ownerIdBack"
          label={documents.idBack}
          file={ownerIdBack}
          hint={common.uploadHint}
          common={common}
          error={errors.ownerIdBack?.message}
          onChange={(file) => setValue("ownerIdBack", file as File, { shouldValidate: true })}
        />
      </div>
    </section>
  );
}
