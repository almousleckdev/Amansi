import { SelectField } from "../shared/select-field";
import { TextField } from "../shared/text-field";
import type { VendorStepProps } from "./vendor-step-props";

export function VendorOwnerStep({ copy, form }: VendorStepProps) {
  const { register, formState } = form;
  const { owner } = copy.vendor;
  return (
    <section className="grid gap-5 sm:grid-cols-2">
      <TextField id="ownerFullName" label={owner.fullName} error={formState.errors.ownerFullName?.message} {...register("ownerFullName")} />
      <SelectField
        id="ownerIdDocumentType"
        label={owner.idType}
        placeholder={owner.selectIdType}
        options={Object.entries(owner.types).map(([value, label]) => ({ value, label }))}
        error={formState.errors.ownerIdDocumentType?.message}
        {...register("ownerIdDocumentType")}
      />
    </section>
  );
}
