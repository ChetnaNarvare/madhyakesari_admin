package com.khabardarpan.api.common;

/** HTTP 429: too many failed login attempts. The message is shown to the user. */
public class TooManyRequestsException extends RuntimeException {

    public TooManyRequestsException(String message) {
        super(message);
    }
}
