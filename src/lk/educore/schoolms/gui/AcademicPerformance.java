package lk.educore.schoolms.gui;

import lk.educore.schoolms.model.MySQL;
import lk.educore.schoolms.model.UserSession;
import lk.educore.schoolms.validate.JOptionIcon;

import javax.swing.*;
import javax.swing.table.*;
import java.awt.*;
import java.sql.*;

/**
 * Academic Performance Panel
 * Subject-wise analysis, student performance tracking, and academic reports
 */
public class AcademicPerformance extends JPanel {

    private JTable performanceTable;
    private DefaultTableModel tableModel;
    private JComboBox<GradeOption> cmbGrade;
    private JComboBox<String> cmbSubject;
    private JButton btnAnalyze, btnRefresh;

    private static final class GradeOption {

        private final int gradeId;
        private final String label;

        GradeOption(int gradeId, String label) {
            this.gradeId = gradeId;
            this.label = label;
        }

        @Override
        public String toString() {
            return label;
        }
    }

    public AcademicPerformance() {
        initComponents();
        loadPerformanceData();
    }

    private void initComponents() {
        setLayout(new BorderLayout(10, 10));
        setBorder(BorderFactory.createEmptyBorder(10, 10, 10, 10));

        // Header panel
        JPanel headerPanel = new JPanel(new BorderLayout(10, 10));
        
        JLabel titleLabel = new JLabel("Academic Performance");
        titleLabel.setFont(new Font("Segoe UI", Font.BOLD, 18));
        headerPanel.add(titleLabel, BorderLayout.WEST);

        // Filter panel
        JPanel filterPanel = new JPanel(new FlowLayout(FlowLayout.RIGHT));
        
        cmbGrade = new JComboBox<>();
        loadGrades();
        
        cmbSubject = new JComboBox<>();
        GradeOption initialGrade = (GradeOption) cmbGrade.getSelectedItem();
        loadSubjects(initialGrade != null ? initialGrade.gradeId : -1);
        cmbGrade.addActionListener(e -> {
            GradeOption selectedGrade = (GradeOption) cmbGrade.getSelectedItem();
            loadSubjects(selectedGrade != null ? selectedGrade.gradeId : -1);
        });
        
        btnAnalyze = new JButton("Analyze");
        btnAnalyze.addActionListener(e -> analyzePerformance());
        
        btnRefresh = new JButton("Refresh");
        btnRefresh.addActionListener(e -> loadPerformanceData());

        filterPanel.add(new JLabel("Grade:"));
        filterPanel.add(cmbGrade);
        filterPanel.add(new JLabel("Subject:"));
        filterPanel.add(cmbSubject);
        filterPanel.add(btnAnalyze);
        filterPanel.add(btnRefresh);
        
        headerPanel.add(filterPanel, BorderLayout.EAST);
        add(headerPanel, BorderLayout.NORTH);

        // Table
        tableModel = new DefaultTableModel(
            new Object[]{"Student ID", "Student Name", "Subject", "Exam", "Marks", "Grade"}, 0
        ) {
            @Override
            public boolean isCellEditable(int row, int column) {
                return false;
            }
        };

        performanceTable = new JTable(tableModel);
        performanceTable.setSelectionMode(ListSelectionModel.SINGLE_SELECTION);
        performanceTable.setRowHeight(25);
        performanceTable.getTableHeader().setFont(new Font("Segoe UI", Font.BOLD, 12));

        JScrollPane scrollPane = new JScrollPane(performanceTable);
        add(scrollPane, BorderLayout.CENTER);
    }

    private void loadGrades() {
        try {
            String query = "SELECT DISTINCT g.grade_id, g.grade_name, g.section FROM grade g ";
            if (UserSession.get() != null && UserSession.get().isTeacher()) {
                query += "JOIN teacher_class tc ON g.grade_id = tc.grade_id " +
                         "WHERE tc.teacher_NIC = '" + UserSession.get().getTeacherNIC() + "' ";
            }
            query += "ORDER BY g.grade_name, g.section";

            ResultSet rs = MySQL.executeSearch(query);
            
            while (rs.next()) {
                String label = rs.getString("grade_name");
                String section = rs.getString("section");
                if (section != null && !section.isEmpty()) {
                    label += " - " + section;
                }
                cmbGrade.addItem(new GradeOption(rs.getInt("grade_id"), label));
            }
            
            rs.close();
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void loadSubjects(int gradeId) {
        try {
            cmbSubject.removeAllItems();
            String query = "SELECT DISTINCT s.subject_name FROM subject s ";
            if (UserSession.get() != null && UserSession.get().isTeacher()) {
                query += "JOIN teacher_subject ts ON s.subject_id = ts.subject_id " +
                         "WHERE ts.teacher_NIC = '" + UserSession.get().getTeacherNIC() + "' ";
                if (gradeId > 0) {
                    query += "AND ts.grade_id = " + gradeId + " ";
                }
            } else if (gradeId > 0) {
                query += "WHERE s.grade_id = " + gradeId + " ";
            }
            query += "ORDER BY s.subject_name";

            ResultSet rs = MySQL.executeSearch(query);
            
            while (rs.next()) {
                cmbSubject.addItem(rs.getString("subject_name"));
            }
            
            rs.close();
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void loadPerformanceData() {
        applyFilters(false);
    }

    private void analyzePerformance() {
        applyFilters(true);
    }

    /**
     * Apply the selected grade section and subject to the report. The initial
     * load uses the same filters as the Analyze button instead of ignoring them.
     */
    private void applyFilters(boolean showEmptyMessage) {
        GradeOption grade = (GradeOption) cmbGrade.getSelectedItem();
        String subject = (String) cmbSubject.getSelectedItem();

        try {
            tableModel.setRowCount(0);

            String query = "SELECT r.student_id, s.first_name, s.last_name, sub.subject_name, e.exam_name, " +
                          "r.marks_obtained, r.grade_letter " +
                          "FROM result r " +
                          "JOIN student s ON r.student_id = s.student_id " +
                          "JOIN exam e ON r.exam_id = e.exam_id " +
                          "JOIN subject sub ON e.subject_id = sub.subject_id " +
                          "WHERE 1=1 ";
            if (grade != null) {
                query += "AND e.grade_id = " + grade.gradeId + " ";
            }
            if (subject != null && !subject.isEmpty()) {
                query += "AND sub.subject_name = '" + subject + "' ";
            }
            if (UserSession.get() != null && UserSession.get().isTeacher()) {
                query += "AND EXISTS (SELECT 1 FROM teacher_subject ts "
                        + "WHERE ts.teacher_NIC = '" + UserSession.get().getTeacherNIC() + "' "
                        + "AND ts.subject_id = e.subject_id AND ts.grade_id = e.grade_id) ";
            }
            query += "ORDER BY r.marks_obtained DESC LIMIT 50";

            ResultSet rs = MySQL.executeSearch(query);

            boolean hasData = false;
            while (rs.next()) {
                hasData = true;
                String studentId = rs.getString("student_id");
                String studentName = rs.getString("first_name") + " " + rs.getString("last_name");
                String sub = rs.getString("subject_name");
                String exam = rs.getString("exam_name");
                double marks = rs.getDouble("marks_obtained");
                String gradeLetter = rs.getString("grade_letter");
                
                tableModel.addRow(new Object[]{studentId, studentName, sub, exam, marks, gradeLetter});
            }
            
            rs.close();
            
            if (!hasData && showEmptyMessage) {
                String gradeLabel = grade != null ? grade.label : "All grades";
                JOptionIcon.showInfoDialog(this, "No performance records found for " + gradeLabel
                        + (subject != null ? " - " + subject : ""));
            }
            
        } catch (Exception e) {
            JOptionIcon.showErrorDialog(this, "Error analyzing performance data: " + e.getMessage());
        }
    }
}