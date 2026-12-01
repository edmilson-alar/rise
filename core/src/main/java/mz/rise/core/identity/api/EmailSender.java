package mz.rise.core.identity.api;

/**
 * Port that sends identity emails (staff invitations and password-reset links). The default
 * adapter is a fake that logs {@code FAKE-EMAIL template=<template> to=<masked> link=<link>};
 * a real adapter replaces it by configuration ({@code rise.delivery.emails}).
 */
public interface EmailSender {

    void send(EmailMessage message);

    /**
     * @param template  what the email is, for example {@code staff-invitation} or {@code staff-password-reset}
     * @param to        lower-case email address
     * @param firstName the recipient's first name, for the greeting
     * @param link      the link to open (set-password page)
     * @param language  pt or en
     */
    record EmailMessage(String template, String to, String firstName, String link, String language) {
    }
}
