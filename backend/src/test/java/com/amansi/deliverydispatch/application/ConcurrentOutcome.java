package com.amansi.deliverydispatch.application;

record ConcurrentOutcome(Object value, Throwable error) {

    boolean succeeded() {
        return error == null;
    }
}
