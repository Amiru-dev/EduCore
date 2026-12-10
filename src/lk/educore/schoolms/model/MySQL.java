package lk.educore.schoolms.model;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.sql.*;
import java.util.Base64;
import java.util.Properties;
import javax.crypto.*;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import javax.sql.RowSetMetaData;
import javax.sql.rowset.CachedRowSet;
import javax.sql.rowset.RowSetProvider;

/**
 * MySQL Database Connection Manager Handles encrypted database configuration
 * and connection management for the EduCore School Management System.
 */
public class MySQL {

    private static final String CONFIG_FILE = "dbinfor.ser";
    private static final String CONFIG_DIRECTORY = ".educore";
    private static final String KEY_FILE = "dbinfor.key";
    private static final String CONFIG_KEY_ENV = "EDUCORE_CONFIG_KEY";

    // Kept only to read configuration files written by older EduCore versions.
    private static final String LEGACY_ENCRYPTION_KEY = "EduCoreSchool2026";
    private static final String GCM_PREFIX = "gcm:";
    private static final int GCM_IV_LENGTH = 12;
    private static final int GCM_TAG_BITS = 128;

    private static Connection connection;
    private static String dbHost;
    private static String dbPort;
    private static String dbName;
    private static String dbUser;
    private static String dbPassword;
    private static String dumpPath;
    private static String backupPath;

    /**
     * Initialize database configuration from encrypted file.
     */
    public static synchronized void initConfig() {
        File configFile = findConfigFile();
        if (configFile == null) {
            return;
        }

        try (ObjectInputStream ois = new ObjectInputStream(new FileInputStream(configFile))) {
            Properties props = (Properties) ois.readObject();
            String encryptedData = props.getProperty("dbconfig");
            if (encryptedData == null) {
                return;
            }

            String decryptedData = decrypt(encryptedData);
            String[] parts = decryptedData.split("\\|", -1);
            if (parts.length >= 7) {
                dbHost = parts[0];
                dbPort = parts[1];
                dbName = parts[2];
                dbUser = parts[3];
                dbPassword = parts[4];
                dumpPath = parts[5];
                backupPath = parts[6];

                // Migrate legacy ECB configuration to the current authenticated format.
                if (!encryptedData.startsWith(GCM_PREFIX)) {
                    saveConfig(dbHost, dbPort, dbName, dbUser, dbPassword, dumpPath, backupPath);
                }
            }
        } catch (Exception e) {
            // Never delete a configuration file automatically. A damaged or
            // unreadable file may still be recoverable by the user.
            System.err.println("Failed to read database configuration: " + e.getMessage());
        }
    }

    /**
     * Save database configuration to encrypted file.
     */
    public static synchronized void saveConfig(String host, String port, String name, String user,
            String password, String dump, String backup) {
        try {
            dbHost = host;
            dbPort = port;
            dbName = name;
            dbUser = user;
            dbPassword = password;
            dumpPath = dump;
            backupPath = backup;

            String data = host + "|" + port + "|" + name + "|" + user + "|"
                    + password + "|" + dump + "|" + backup;
            String encryptedData = encrypt(data);

            Properties props = new Properties();
            props.setProperty("dbconfig", encryptedData);

            Path directory = getConfigDirectory();
            Files.createDirectories(directory);
            Path target = directory.resolve(CONFIG_FILE);
            Path temporary = directory.resolve(CONFIG_FILE + ".tmp");

            try (ObjectOutputStream oos = new ObjectOutputStream(Files.newOutputStream(temporary))) {
                oos.writeObject(props);
            }
            try {
                Files.move(temporary, target, StandardCopyOption.REPLACE_EXISTING,
                        StandardCopyOption.ATOMIC_MOVE);
            } catch (AtomicMoveNotSupportedException e) {
                Files.move(temporary, target, StandardCopyOption.REPLACE_EXISTING);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Encrypt using AES-GCM. A fresh random IV is stored with every value.
     */
    private static String encrypt(String data) throws Exception {
        byte[] iv = new byte[GCM_IV_LENGTH];
        new SecureRandom().nextBytes(iv);

        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.ENCRYPT_MODE, getConfigKey(), new GCMParameterSpec(GCM_TAG_BITS, iv));
        byte[] encrypted = cipher.doFinal(data.getBytes(StandardCharsets.UTF_8));

        ByteArrayOutputStream output = new ByteArrayOutputStream(iv.length + encrypted.length);
        output.write(iv);
        output.write(encrypted);
        return GCM_PREFIX + Base64.getEncoder().encodeToString(output.toByteArray());
    }

    /**
     * Decrypt current GCM values and legacy AES/ECB values from older installs.
     */
    private static String decrypt(String encryptedData) throws Exception {
        if (encryptedData.startsWith(GCM_PREFIX)) {
            byte[] combined = Base64.getDecoder().decode(encryptedData.substring(GCM_PREFIX.length()));
            if (combined.length <= GCM_IV_LENGTH) {
                throw new IllegalArgumentException("Invalid encrypted configuration");
            }

            byte[] iv = java.util.Arrays.copyOfRange(combined, 0, GCM_IV_LENGTH);
            byte[] cipherText = java.util.Arrays.copyOfRange(combined, GCM_IV_LENGTH, combined.length);

            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, getConfigKey(), new GCMParameterSpec(GCM_TAG_BITS, iv));
            return new String(cipher.doFinal(cipherText), StandardCharsets.UTF_8);
        }

        // Legacy AES/ECB support.
        byte[] keyBytes = new byte[16];
        byte[] originalKey = LEGACY_ENCRYPTION_KEY.getBytes(StandardCharsets.UTF_8);
        System.arraycopy(originalKey, 0, keyBytes, 0, Math.min(originalKey.length, keyBytes.length));
        SecretKeySpec legacyKey = new SecretKeySpec(keyBytes, "AES");

        Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5Padding");
        cipher.init(Cipher.DECRYPT_MODE, legacyKey);
        byte[] decodedBytes = Base64.getDecoder().decode(encryptedData);
        return new String(cipher.doFinal(decodedBytes), StandardCharsets.UTF_8);
    }

    /**
     * Resolve the configuration key from the environment or a per-install key
     * file. This avoids compiling a single shared encryption key into the JAR.
     */
    private static SecretKeySpec getConfigKey() throws Exception {
        String configuredKey = System.getenv(CONFIG_KEY_ENV);
        if (configuredKey != null && !configuredKey.trim().isEmpty()) {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(configuredKey.getBytes(StandardCharsets.UTF_8));
            return new SecretKeySpec(digest, "AES");
        }

        Path keyPath = getConfigDirectory().resolve(KEY_FILE);
        byte[] keyBytes;
        if (Files.exists(keyPath)) {
            keyBytes = Files.readAllBytes(keyPath);
        } else {
            Files.createDirectories(keyPath.getParent());
            keyBytes = new byte[32];
            new SecureRandom().nextBytes(keyBytes);
            Files.write(keyPath, keyBytes, StandardOpenOption.CREATE_NEW);
            restrictToOwner(keyPath);
        }

        if (keyBytes.length != 32) {
            throw new IllegalStateException("Invalid database configuration key file");
        }
        return new SecretKeySpec(keyBytes, "AES");
    }

    private static void restrictToOwner(Path path) {
        try {
            java.nio.file.attribute.PosixFilePermission ownerReadWrite =
                    java.nio.file.attribute.PosixFilePermission.OWNER_READ;
            java.util.Set<java.nio.file.attribute.PosixFilePermission> permissions =
                    java.util.EnumSet.of(ownerReadWrite,
                            java.nio.file.attribute.PosixFilePermission.OWNER_WRITE);
            Files.setPosixFilePermissions(path, permissions);
        } catch (UnsupportedOperationException | IOException ignored) {
            // Windows does not expose POSIX permissions; the key still lives
            // under the current user's profile rather than the source tree.
        }
    }

    private static Path getConfigDirectory() {
        return Paths.get(System.getProperty("user.home"), CONFIG_DIRECTORY);
    }

    private static File findConfigFile() {
        Path current = getConfigDirectory().resolve(CONFIG_FILE);
        if (Files.exists(current)) {
            return current.toFile();
        }

        // Fall back to old working-directory installs.
        File legacy = new File(CONFIG_FILE);
        return legacy.exists() ? legacy : null;
    }

    private static String buildUrl() {
        return "jdbc:mysql://" + dbHost + ":" + dbPort + "/" + dbName
                + "?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    }

    /**
     * Get the shared application connection. Do not use this connection for
     * transactions; call {@link #openConnection()} for an owned connection.
     */
    public static synchronized Connection getConnection() throws SQLException {
        if (connection == null || connection.isClosed()) {
            initConfig();
            if (dbHost == null || dbName == null) {
                throw new SQLException("Database configuration is missing or unreadable");
            }
            connection = DriverManager.getConnection(buildUrl(), dbUser, dbPassword);
        }
        return connection;
    }

    /**
     * Open a new connection owned by the caller. The caller must close it.
     */
    public static Connection openConnection() throws SQLException {
        initConfig();
        if (dbHost == null || dbName == null) {
            throw new SQLException("Database configuration is missing or unreadable");
        }
        return DriverManager.getConnection(buildUrl(), dbUser, dbPassword);
    }

    /**
     * Execute a SELECT query and return a disconnected, fully materialised
     * result set. The JDBC statement and result set are closed before return,
     * so callers no longer leak driver resources.
     */
    public static ResultSet executeSearch(String query) throws Exception {
        try (Statement statement = getConnection().createStatement();
                ResultSet resultSet = statement.executeQuery(query)) {
            CachedRowSet rowSet = RowSetProvider.newFactory().createCachedRowSet();
            rowSet.populate(resultSet);
            // CachedRowSetImpl looks up columns by getColumnName() rather than
            // getColumnLabel(), which breaks SQL aliases (e.g. "col AS alias").
            if (rowSet.getMetaData() instanceof RowSetMetaData) {
                RowSetMetaData rowSetMetaData = (RowSetMetaData) rowSet.getMetaData();
                int columnCount = rowSetMetaData.getColumnCount();
                for (int i = 1; i <= columnCount; i++) {
                    String label = rowSetMetaData.getColumnLabel(i);
                    if (label != null && !label.isEmpty()) {
                        rowSetMetaData.setColumnName(i, label);
                    }
                }
            }
            return rowSet;
        }
    }

    /**
     * Execute INSERT, UPDATE or DELETE queries.
     */
    public static int executeIUD(String query) throws Exception {
        try (Statement statement = getConnection().createStatement()) {
            return statement.executeUpdate(query);
        }
    }

    /**
     * Close database connection.
     */
    public static synchronized void closeConnection() {
        try {
            if (connection != null && !connection.isClosed()) {
                connection.close();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            connection = null;
        }
    }

    /**
     * Test database connection.
     */
    public static boolean testConnection(String host, String port, String name, String user, String password) {
        try {
            String url = "jdbc:mysql://" + host + ":" + port + "/" + name
                    + "?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
            try (Connection testConn = DriverManager.getConnection(url, user, password)) {
                return true;
            }
        } catch (SQLException e) {
            return false;
        }
    }

    public static String getDbHost() {
        return dbHost;
    }

    public static String getDbPort() {
        return dbPort;
    }

    public static String getDbName() {
        return dbName;
    }

    public static String getDbUser() {
        return dbUser;
    }

    public static String getDumpPath() {
        return dumpPath;
    }

    public static String getDbPassword() {
        return dbPassword;
    }

    public static String getBackupPath() {
        return backupPath;
    }

    /**
     * Check if configuration exists.
     */
    public static boolean configExists() {
        return findConfigFile() != null;
    }

    /**
     * Delete configuration file. The encryption key is deliberately retained so
     * an accidentally deleted configuration can be restored without losing
     * the ability to decrypt a backup.
     */
    public static void deleteConfig() {
        try {
            Files.deleteIfExists(getConfigDirectory().resolve(CONFIG_FILE));
            Files.deleteIfExists(Paths.get(CONFIG_FILE));
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
}
