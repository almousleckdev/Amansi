const _shortCodeLength = 4;

String shortOrderCode(String reference) =>
    reference.length <= _shortCodeLength ? reference : reference.substring(reference.length - _shortCodeLength);
