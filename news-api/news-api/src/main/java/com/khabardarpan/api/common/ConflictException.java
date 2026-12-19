package com.khabardarpan.api.common;

/** HTTP 409: the change clashes with existing data, e.g. deleting a category that still has articles. The message is shown to the user. */
public class ConflictException extends RuntimeException {

    public ConflictException(String message) {
        super(message);
    }
}
