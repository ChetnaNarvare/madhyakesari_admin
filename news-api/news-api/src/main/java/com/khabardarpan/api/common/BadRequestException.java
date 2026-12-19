package com.khabardarpan.api.common;

/** HTTP 400: bad input from the admin panel, e.g. a duplicate slug. The message is shown to the user. */
public class BadRequestException extends RuntimeException {

    public BadRequestException(String message) {
        super(message);
    }
}
