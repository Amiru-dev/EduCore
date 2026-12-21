package lk.educore.schoolms.email;

import lk.educore.schoolms.exceptions.EmailException;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * Resolves the credentials used for outgoing EduCore email.
 *
 * <p>Secrets are never stored in source control. The SMTP password (a Gmail app
 * password) is read only from the {@code .env} file in the project root
 * (the application's working directory). The file is git-ignored; copy
 * {@code .env.example} to {@code .env} and fill in the password.</p>
 *
 * <p>The password is resolved each time an email is sent, so editing the
 * {@code .env} file takes effect without restarting the application.</p>
 */
final class EmailConfig {

    /**
     * Key holding the SMTP password in the {@code .env} file.
     */
    static final String PASSWORD_KEY = "EDUCORE_EMAIL_PASSWORD";

    /**
     * Name of the file holding local secrets, resolved against the working
     * directory.
     */
    private static final String ENV_FILE = ".env";

    private EmailConfig() {
    }

    /**
     * Read the SMTP password from the {@code .env} file.
     *
     * @return the configured password
     * @throws EmailException if no password has been configured
     */
    static String password() throws EmailException {
        String password = readValue(Paths.get(ENV_FILE), PASSWORD_KEY);
        if (isBlank(password)) {
            throw new EmailException(
                    "Email password is not configured. Add " + PASSWORD_KEY
                    + " to the .env file in the project root (see .env.example).",
                    EmailException.ErrorType.AUTHENTICATION_FAILED);
        }
        return password;
    }

    /**
     * Read a single key from a {@code .env} file. Supports blank lines, full
     * line {@code #} comments, an optional {@code export} prefix, and single-
     * or double-quoted values.
     *
     * @param file the file to read
     * @param key the key to look up
     * @return the value, or {@code null} when the file or key is missing
     */
    private static String readValue(Path file, String key) {
        if (!Files.isRegularFile(file)) {
            return null;
        }
        try {
            for (String line : Files.readAllLines(file, StandardCharsets.UTF_8)) {
                String trimmed = line.trim();
                if (trimmed.isEmpty() || trimmed.startsWith("#")) {
                    continue;
                }
                if (trimmed.startsWith("export ")) {
                    trimmed = trimmed.substring("export ".length()).trim();
                }
                int separator = trimmed.indexOf('=');
                if (separator <= 0) {
                    continue;
                }
                String name = trimmed.substring(0, separator).trim();
                if (!name.equals(key)) {
                    continue;
                }
                return unquote(trimmed.substring(separator + 1).trim());
            }
        } catch (IOException e) {
            // Unreadable files are treated as missing; the caller reports the
            // missing password with a clear message.
        }
        return null;
    }

    /**
     * Remove one layer of matching surrounding quotes from a value.
     *
     * @param value the raw value from the file
     * @return the unquoted value
     */
    private static String unquote(String value) {
        if (value.length() >= 2) {
            char first = value.charAt(0);
            char last = value.charAt(value.length() - 1);
            if ((first == '"' && last == '"') || (first == '\'' && last == '\'')) {
                return value.substring(1, value.length() - 1);
            }
        }
        return value;
    }

    /**
     * @param value the value to test
     * @return true when the value is null or contains only whitespace
     */
    private static boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
