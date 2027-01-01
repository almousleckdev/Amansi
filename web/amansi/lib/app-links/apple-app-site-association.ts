import { CUSTOMER_APP_APPLE_TEAM, CUSTOMER_APP_ID, TABLE_LINK_PATH } from "./customer-app";

export function appleAppSiteAssociation() {
  return {
    applinks: {
      details: [
        {
          appIDs: [`${CUSTOMER_APP_APPLE_TEAM}.${CUSTOMER_APP_ID}`],
          components: [{ "/": TABLE_LINK_PATH }],
        },
      ],
    },
  };
}
