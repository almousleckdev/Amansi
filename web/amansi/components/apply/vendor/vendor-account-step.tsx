import { PasswordField } from "../shared/password-field";
import type { VendorStepProps } from "./vendor-step-props";

export function VendorAccountStep({ copy, form }: VendorStepProps) {
  const { register, formState } = form;
  const { vendor, common } = copy;
  return (
    <section className="space-y-6">
      <p className="text-muted">{vendor.account.intro}</p>
      <div className="grid gap-5 sm:grid-cols-2">
        <PasswordField
          id="password"
          label={vendor.account.password}
          showLabel={common.show}
          hideLabel={common.hide}
          error={formState.errors.password?.message}
          {...register("password")}
        />
        <PasswordField
          id="confirmPassword"
          label={vendor.account.confirmPassword}
          showLabel={common.show}
          hideLabel={common.hide}
          error={formState.errors.confirmPassword?.message}
          {...register("confirmPassword")}
        />
      </div>
    </section>
  );
}
