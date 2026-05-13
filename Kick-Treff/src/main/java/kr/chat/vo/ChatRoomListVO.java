package kr.chat.vo;

import java.util.Date;

/**
 * 사용자 채팅 목록 화면용 VO
 * 
 * ZBOARD_CHATROOM + ZBOARD_CHAT + USERS 조회 결과를 담는다.
 */
public class ChatRoomListVO {

    private int chatroomNum;
    private int boardNum;
    private String boardTitle;

    // 상대방 정보
    private int partnerNum;
    private String partnerNickname;
    private String partnerProfileImage;
    private int partnerRole;
    private int partnerStatus;

    // 최근 메시지 정보
    private int lastChatNum;
    private int lastSenderNum;
    private String lastMessage;
    private String lastMessagePreview;
    private Date lastMessageAt;
    private String lastMessageTimeLabel;

    // 채팅방 생성일
    private Date roomDate;
    private String roomDateLabel;

    // 읽지 않은 메시지 수
    private int unreadCount;

    // 메시지 존재 여부
    private boolean hasMessage;

    public int getChatroomNum() {
        return chatroomNum;
    }

    public void setChatroomNum(int chatroomNum) {
        this.chatroomNum = chatroomNum;
    }

    public int getBoardNum() {
        return boardNum;
    }

    public void setBoardNum(int boardNum) {
        this.boardNum = boardNum;
    }

    public String getBoardTitle() {
        return boardTitle;
    }

    public void setBoardTitle(String boardTitle) {
        this.boardTitle = boardTitle;
    }

    public int getPartnerNum() {
        return partnerNum;
    }

    public void setPartnerNum(int partnerNum) {
        this.partnerNum = partnerNum;
    }

    public String getPartnerNickname() {
        return partnerNickname;
    }

    public void setPartnerNickname(String partnerNickname) {
        this.partnerNickname = partnerNickname;
    }

    public String getPartnerProfileImage() {
        return partnerProfileImage;
    }

    public void setPartnerProfileImage(String partnerProfileImage) {
        this.partnerProfileImage = partnerProfileImage;
    }

    public int getPartnerRole() {
        return partnerRole;
    }

    public void setPartnerRole(int partnerRole) {
        this.partnerRole = partnerRole;
    }

    public int getPartnerStatus() {
        return partnerStatus;
    }

    public void setPartnerStatus(int partnerStatus) {
        this.partnerStatus = partnerStatus;
    }

    public int getLastChatNum() {
        return lastChatNum;
    }

    public void setLastChatNum(int lastChatNum) {
        this.lastChatNum = lastChatNum;
    }

    public int getLastSenderNum() {
        return lastSenderNum;
    }

    public void setLastSenderNum(int lastSenderNum) {
        this.lastSenderNum = lastSenderNum;
    }

    public String getLastMessage() {
        return lastMessage;
    }

    public void setLastMessage(String lastMessage) {
        this.lastMessage = lastMessage;
    }

    public String getLastMessagePreview() {
        return lastMessagePreview;
    }

    public void setLastMessagePreview(String lastMessagePreview) {
        this.lastMessagePreview = lastMessagePreview;
    }

    public Date getLastMessageAt() {
        return lastMessageAt;
    }

    public void setLastMessageAt(Date lastMessageAt) {
        this.lastMessageAt = lastMessageAt;
    }

    public String getLastMessageTimeLabel() {
        return lastMessageTimeLabel;
    }

    public void setLastMessageTimeLabel(String lastMessageTimeLabel) {
        this.lastMessageTimeLabel = lastMessageTimeLabel;
    }

    public Date getRoomDate() {
        return roomDate;
    }

    public void setRoomDate(Date roomDate) {
        this.roomDate = roomDate;
    }

    public String getRoomDateLabel() {
        return roomDateLabel;
    }

    public void setRoomDateLabel(String roomDateLabel) {
        this.roomDateLabel = roomDateLabel;
    }

    public int getUnreadCount() {
        return unreadCount;
    }

    public void setUnreadCount(int unreadCount) {
        this.unreadCount = unreadCount;
    }

    public boolean isHasMessage() {
        return hasMessage;
    }

    public void setHasMessage(boolean hasMessage) {
        this.hasMessage = hasMessage;
    }

    /**
     * JSP에서 읽지 않은 채팅방 강조 여부를 판단할 때 사용
     */
    public boolean isUnread() {
        return unreadCount > 0;
    }

    /**
     * 프로필 이미지가 없을 때 원형 아바타에 표시할 첫 글자
     */
    public String getPartnerInitial() {
        if (partnerNickname == null || partnerNickname.trim().length() == 0) {
            return "U";
        }
        return partnerNickname.trim().substring(0, 1);
    }

    /**
     * 상대방이 탈퇴 회원인지 확인
     * USERS.status = 3 을 DELETED로 가정
     */
    public boolean isPartnerDeleted() {
        return partnerStatus == 3;
    }
}