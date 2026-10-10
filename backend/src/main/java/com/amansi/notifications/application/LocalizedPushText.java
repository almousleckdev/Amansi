package com.amansi.notifications.application;

record LocalizedPushText(String frenchTitle, String frenchBody, String englishTitle, String englishBody) {

    String title(String language) {
        return "en".equals(language) ? englishTitle : frenchTitle;
    }

    String body(String language) {
        return "en".equals(language) ? englishBody : frenchBody;
    }
}
