enum RoomTableState {
  toConfirm,
  wantsToPayCash,
  cooking,
  toCollect,
  payingInApp,
  readyToFree;

  bool get isPaying => this == wantsToPayCash || this == payingInApp;
}
