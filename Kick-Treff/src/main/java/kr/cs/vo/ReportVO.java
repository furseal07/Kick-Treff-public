package kr.cs.vo;

import java.sql.Date;

/**
 * 관리자 신고 관리 VO
 *
 * REPORT.status      : 1=PROCESSING, 2=COMPLETED, 3=REJECTED
 * REPORT.report_type : '1'=게시글, '2'=댓글, '3'=회원
 */
public class ReportVO {

    private long report_num;
    private long user_num;
    private long target_id;
    private String report_type;
    private String reason;
    private int status;
    private Date created_at;
    private String response;
    private Date processed_at;

    private String reporterNickname;
    private String reporterLoginId;
    private String targetNickname;
    private String targetLoginId;
    private int targetStatus;
    private int targetRole;

    public long getReport_num() {
        return report_num;
    }

    public void setReport_num(long report_num) {
        this.report_num = report_num;
    }

    public long getUser_num() {
        return user_num;
    }

    public void setUser_num(long user_num) {
        this.user_num = user_num;
    }

    public long getTarget_id() {
        return target_id;
    }

    public void setTarget_id(long target_id) {
        this.target_id = target_id;
    }

    public String getReport_type() {
        return report_type;
    }

    public void setReport_type(String report_type) {
        this.report_type = report_type;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public Date getCreated_at() {
        return created_at;
    }

    public void setCreated_at(Date created_at) {
        this.created_at = created_at;
    }

    public String getResponse() {
        return response;
    }

    public void setResponse(String response) {
        this.response = response;
    }

    public Date getProcessed_at() {
        return processed_at;
    }

    public void setProcessed_at(Date processed_at) {
        this.processed_at = processed_at;
    }

    public String getReporterNickname() {
        return reporterNickname;
    }

    public void setReporterNickname(String reporterNickname) {
        this.reporterNickname = reporterNickname;
    }

    public String getReporterLoginId() {
        return reporterLoginId;
    }

    public void setReporterLoginId(String reporterLoginId) {
        this.reporterLoginId = reporterLoginId;
    }

    public String getTargetNickname() {
        return targetNickname;
    }

    public void setTargetNickname(String targetNickname) {
        this.targetNickname = targetNickname;
    }

    public String getTargetLoginId() {
        return targetLoginId;
    }

    public void setTargetLoginId(String targetLoginId) {
        this.targetLoginId = targetLoginId;
    }

    public int getTargetStatus() {
        return targetStatus;
    }

    public void setTargetStatus(int targetStatus) {
        this.targetStatus = targetStatus;
    }

    public int getTargetRole() {
        return targetRole;
    }

    public void setTargetRole(int targetRole) {
        this.targetRole = targetRole;
    }

    public String getReportTypeLabel() {
        if ("1".equals(report_type)) return "게시글";
        if ("2".equals(report_type)) return "댓글";
        if ("3".equals(report_type)) return "회원";
        return "기타";
    }

    public String getStatusLabel() {
        if (status == 1) return "처리대기";
        if (status == 2) return "처리완료";
        if (status == 3) return "반려";
        return "미정";
    }

    public String getTargetStatusLabel() {
        if (targetStatus == 1) return "ACTIVE";
        if (targetStatus == 2) return "SUSPENDED";
        if (targetStatus == 3) return "DELETED";
        return "UNKNOWN";
    }
}