export type TrackingPositionEvent = {
  type: "POSITION";
  deliveryId: string;
  latitude: number;
  longitude: number;
  accuracyMeters: number;
  recordedAt: string;
};
