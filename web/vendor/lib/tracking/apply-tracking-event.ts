import type { LiveTrackingState } from "./live-tracking-state";
import type { TrackingEvent } from "./tracking-event";

export function applyTrackingEvent(state: LiveTrackingState, event: TrackingEvent): LiveTrackingState {
  switch (event.type) {
    case "POSITION": {
      const latest = state.position?.recordedAt;
      if (latest !== undefined && Date.parse(event.recordedAt) <= Date.parse(latest)) return state;
      return {
        ...state,
        position: { latitude: event.latitude, longitude: event.longitude, recordedAt: event.recordedAt },
      };
    }
    case "STATUS":
      return state.status === event.status ? state : { ...state, status: event.status };
    case "ENDED":
      return state.ended === event.reason ? state : { ...state, ended: event.reason };
  }
}
