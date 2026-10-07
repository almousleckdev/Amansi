export function platformEarnings(figures: { serviceFees: number; driverFees: number }): number {
  return figures.serviceFees + figures.driverFees;
}
