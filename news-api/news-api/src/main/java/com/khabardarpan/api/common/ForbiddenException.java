package com.khabardarpan.api.common;

/** HTTP 403: the logged-in user's role isn't allowed to do this. The message is shown to the user. */
public class ForbiddenException extends RuntimeException {

    public ForbiddenException(String message) {
        super(message);
    }
}
