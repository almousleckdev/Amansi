import type { TrackingEndedEvent } from "./tracking-ended-event";
import type { TrackingPositionEvent } from "./tracking-position-event";
import type { TrackingStatusEvent } from "./tracking-status-event";

export type TrackingEvent = TrackingPositionEvent | TrackingStatusEvent | TrackingEndedEvent;
