package com.amansi.notifications.application;

import org.jspecify.annotations.Nullable;

record EmailContent(String subject, EmailSection french, EmailSection english, @Nullable EmailAction action) {
}
