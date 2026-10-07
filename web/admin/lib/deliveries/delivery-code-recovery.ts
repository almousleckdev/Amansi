export type DeliveryCodeRecovery = "unlock" | "force-complete";

type RecoveryCopy = {
  title: string;
  confirm: string;
  success: string;
  failure: string;
  description: (orderReference: string) => string;
};

export const RECOVERY_COPY: Record<DeliveryCodeRecovery, RecoveryCopy> = {
  unlock: {
    title: "Unlock the delivery code",
    confirm: "Unlock code",
    success: "The rider can try the code again.",
    failure: "Could not unlock the delivery code.",
    description: (orderReference) =>
      `Order ${orderReference} goes back to the rider with the wrong-code counter reset, so they can enter the code again.`,
  },
  "force-complete": {
    title: "Complete the delivery without the code",
    confirm: "Complete delivery",
    success: "The delivery was completed.",
    failure: "Could not complete the delivery.",
    description: (orderReference) =>
      `Order ${orderReference} is marked as delivered, the rider is freed and credited their earning. Only do this after you have confirmed the handover with the customer.`,
  },
};
