package com.khabardarpan.api.common;

/** HTTP 401: wrong email/password or not logged in. The message is shown to the user. */
public class UnauthorizedException extends RuntimeException {

    public UnauthorizedException(String message) {
        super(message);
    }
}
