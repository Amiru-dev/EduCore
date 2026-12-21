package lk.educore.schoolms.email;

import lk.educore.schoolms.exceptions.EmailException;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

/**
 * Resolves the credentials used for outgoing EduCore email.
 *
 * <p>Secrets are never stored in source control. The SMTP password (a Gmail app
 * password) is looked up, in order, from:</p>
 * <ol>
 * <li>the {@code educore.email.password} system property,</li>
 * <li>the {@code EDUCORE_EMAIL_PASSWORD} environment variable,</li>
 * <li>a {@code .env} file in the working directory (or the file named by the
 * {@code educore.env.file} system property / {@code EDUCORE_ENV_FILE}
 * environment variable),</li>
 * <li>{@code ~/.educore/.env}.</li>
 * </ol>
 *
 * <p>The password is resolved each time an email is sent, so editing the
 * {@code .env} file takes effect without restarting the application.</p>
 */
final class EmailConfig {

    /**
     * Key holding the SMTP password in the environment or in the {@code .env}
     * file.
     */
    static final String PASSWORD_ENV = "EDUCORE_EMAIL_PASSWORD";

    /**
     * System property holding the SMTP password.
     */
    private static final String PASSWORD_PROPERTY = "educore.email.password";

    /**
     * System property naming an explicit {@code .env} file to read.
     */
    private static final String ENV_FILE_PROPERTY = "educore.env.file";

    /**
     * Environment variable naming an explicit {@code .env} file to read.
     */
    private static final String ENV_FILE_ENV = "EDUCORE_ENV_FILE";

    /**
     * Default {@code .env} file name, resolved against the working directory.
     */
    private static final String DEFAULT_ENV_FILE = ".env";

    private EmailConfig() {
    }

    /**
     * Read the SMTP password from the system property, environment, or
     * {@code .env} file.
     *
     * @return the configured password
     * @throws EmailException if no password has been configured
     */
    static String password() throws EmailException {
        String password = System.getProperty(PASSWORD_PROPERTY);
        if (isBlank(password)) {
            password = System.getenv(PASSWORD_ENV);
        }
        if (isBlank(password)) {
            password = readFromEnvFiles();
        }
        if (isBlank(password)) {
            throw new EmailException(
                    "Email password is not configured. Add " + PASSWORD_ENV
                    + " to a .env file in the project root (see .env.example), "
                    + "or set it as an environment variable.",
                    EmailException.ErrorType.AUTHENTICATION_FAILED);
        }
        return password;
    }

    /**
     * Look up the password in the configured {@code .env} file(s).
     *
     * @return the password, or {@code null} when no file defines it
     */
    private static String readFromEnvFiles() {
        for (Path file : candidateEnvFiles()) {
            String value = readValue(file, PASSWORD_ENV);
            if (!isBlank(value)) {
                return value;
            }
        }
        return null;
    }

    /**
     * Files to search, in order. An explicit file replaces the default
     * locations instead of being added to them.
     *
     * @return the candidate {@code .env} files
     */
    private static List<Path> candidateEnvFiles() {
        String explicit = System.getProperty(ENV_FILE_PROPERTY);
        if (isBlank(explicit)) {
            explicit = System.getenv(ENV_FILE_ENV);
        }
        if (!isBlank(explicit)) {
            return Collections.singletonList(Paths.get(explicit.trim()));
        }

        Path workingDirectoryFile = Paths.get(DEFAULT_ENV_FILE);
        String home = System.getProperty("user.home");
        if (isBlank(home)) {
            return Collections.singletonList(workingDirectoryFile);
        }
        Path homeFile = Paths.get(home, ".educore", DEFAULT_ENV_FILE);
        return Arrays.asList(workingDirectoryFile, homeFile);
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
