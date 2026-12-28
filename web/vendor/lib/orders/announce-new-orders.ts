import { speakFrench, stopSpeaking } from "@/lib/audio/speak-french";
import { newOrderAnnouncement } from "./new-order-announcement";
import { NEW_ORDER_CHIME_MS, playNewOrderChime } from "./play-new-order-chime";
import type { VendorOrder } from "./vendor-order";

const PAUSE_MS = 2_500;

function wait(milliseconds: number, signal: AbortSignal): Promise<void> {
  return new Promise((resolve) => {
    const timer = setTimeout(resolve, milliseconds);
    signal.addEventListener("abort", () => {
      clearTimeout(timer);
      resolve();
    }, { once: true });
  });
}

export async function announceNewOrders(waiting: () => VendorOrder[], signal: AbortSignal): Promise<void> {
  signal.addEventListener("abort", stopSpeaking, { once: true });
  for (let turn = 0; !signal.aborted; turn++) {
    const orders = waiting();
    if (orders.length === 0) return;
    playNewOrderChime();
    await wait(NEW_ORDER_CHIME_MS, signal);
    if (signal.aborted) return;
    await speakFrench(newOrderAnnouncement(orders[turn % orders.length]));
    await wait(PAUSE_MS, signal);
  }
}
