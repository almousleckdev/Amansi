"use client";

import { useState } from "react";
import { PageHeader } from "@/components/layout/page-header";
import type { OrderKind } from "@/lib/orders/order-kind";
import { OrderKindSwitch } from "./order-kind-switch";
import { OrderList } from "./order-list";
import { TableOrderList } from "./table-order-list";

export function OrdersPage() {
  const [kind, setKind] = useState<OrderKind>("DELIVERY");

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Orders" description="Every order placed on Naddina, across all restaurants." />
      <OrderKindSwitch kind={kind} onChange={setKind} />
      {kind === "DELIVERY" ? <OrderList /> : <TableOrderList />}
    </div>
  );
}
