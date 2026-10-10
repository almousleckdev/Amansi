export function extractAddressComponent(
  components: google.maps.GeocoderAddressComponent[] | undefined,
  type: string,
): string | undefined {
  return components?.find((component) => component.types.includes(type))?.long_name;
}
