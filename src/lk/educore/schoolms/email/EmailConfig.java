package lk.educore.schoolms.email;

import lk.educore.schoolms.exceptions.EmailException;

/**
 * Resolves the credentials used for outgoing EduCore email.
 *
 * <p>Secrets are never stored in source control. The SMTP password (a Gmail app
 * password) is read from the {@code EDUCORE_EMAIL_PASSWORD} environment
 * variable, or the {@code educore.email.password} system property, at the time
 * an email is sent.</p>
 */
final class EmailConfig {

    /**
     * Environment variable holding the SMTP password.
     */
    static final String PASSWORD_ENV = "EDUCORE_EMAIL_PASSWORD";

    /**
     * System property holding the SMTP password, used when the environment
     * variable is not set.
     */
    private static final String PASSWORD_PROPERTY = "educore.email.password";

    private EmailConfig() {
    }

    /**
     * Read the SMTP password from the environment.
     *
     * @return the configured password
     * @throws EmailException if no password has been configured
     */
    static String password() throws EmailException {
        String password = System.getenv(PASSWORD_ENV);
        if (password == null || password.trim().isEmpty()) {
            password = System.getProperty(PASSWORD_PROPERTY);
        }
        if (password == null || password.trim().isEmpty()) {
            throw new EmailException(
                    "Email password is not configured. Set the " + PASSWORD_ENV
                    + " environment variable (or the " + PASSWORD_PROPERTY + " system property).",
                    EmailException.ErrorType.AUTHENTICATION_FAILED);
        }
        return password;
    }
}
