import { TrackingSocket } from "./tracking-socket";
import type { TrackingSocketLike } from "./tracking-socket-like";

export type CreateTrackingSocket = (deliveryId: string) => TrackingSocketLike;

export const createTrackingSocket: CreateTrackingSocket = (deliveryId) =>
  new TrackingSocket(process.env.NEXT_PUBLIC_API_BASE_URL ?? "", deliveryId);
