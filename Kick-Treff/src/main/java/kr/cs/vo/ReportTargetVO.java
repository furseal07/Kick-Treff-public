package kr.cs.vo;

public class ReportTargetVO {

    private String targetType;       // POST, COMMENT, USER
    private String reportType;       // 1=게시글, 2=댓글, 3=회원
    private String reportTypeLabel;

    private long targetId;           // 화면에서 넘어온 원본 번호
    private long targetRefId;        // 게시글 번호 / 댓글 번호 / 회원 번호
    private long targetUserNum;      // 실제 제재 대상 회원 번호

    private String targetNickname;
    private String title;
    private String content;
    private String returnUrl;

    public String getTargetType() {
        return targetType;
    }

    public void setTargetType(String targetType) {
        this.targetType = targetType;
    }

    public String getReportType() {
        return reportType;
    }

    public void setReportType(String reportType) {
        this.reportType = reportType;
    }

    public String getReportTypeLabel() {
        return reportTypeLabel;
    }

    public void setReportTypeLabel(String reportTypeLabel) {
        this.reportTypeLabel = reportTypeLabel;
    }

    public long getTargetId() {
        return targetId;
    }

    public void setTargetId(long targetId) {
        this.targetId = targetId;
    }

    public long getTargetRefId() {
        return targetRefId;
    }

    public void setTargetRefId(long targetRefId) {
        this.targetRefId = targetRefId;
    }

    public long getTargetUserNum() {
        return targetUserNum;
    }

    public void setTargetUserNum(long targetUserNum) {
        this.targetUserNum = targetUserNum;
    }

    public String getTargetNickname() {
        return targetNickname;
    }

    public void setTargetNickname(String targetNickname) {
        this.targetNickname = targetNickname;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getReturnUrl() {
        return returnUrl;
    }

    public void setReturnUrl(String returnUrl) {
        this.returnUrl = returnUrl;
    }
}