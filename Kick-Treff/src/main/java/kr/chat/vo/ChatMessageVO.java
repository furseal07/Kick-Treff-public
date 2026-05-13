package kr.chat.vo;

import java.util.Date;

/**
 * 채팅방 메시지 화면용 VO
 *
 * ZBOARD_CHAT + USERS 조회 결과를 담는다.
 */
public class ChatMessageVO {

    private int chatNum;
    private int chatroomNum;

    private int senderNum;
    private String senderNickname;
    private String senderProfileImage;

    private String message;
    private Date chatDate;
    private String chatTimeLabel;

    // 1 = 읽지 않음, 0 = 읽음
    private int readCheck;

    // 로그인 사용자가 보낸 메시지인지 여부
    private boolean mine;

    public int getChatNum() {
        return chatNum;
    }

    public void setChatNum(int chatNum) {
        this.chatNum = chatNum;
    }

    public int getChatroomNum() {
        return chatroomNum;
    }

    public void setChatroomNum(int chatroomNum) {
        this.chatroomNum = chatroomNum;
    }

    public int getSenderNum() {
        return senderNum;
    }

    public void setSenderNum(int senderNum) {
        this.senderNum = senderNum;
    }

    public String getSenderNickname() {
        return senderNickname;
    }

    public void setSenderNickname(String senderNickname) {
        this.senderNickname = senderNickname;
    }

    public String getSenderProfileImage() {
        return senderProfileImage;
    }

    public void setSenderProfileImage(String senderProfileImage) {
        this.senderProfileImage = senderProfileImage;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public Date getChatDate() {
        return chatDate;
    }

    public void setChatDate(Date chatDate) {
        this.chatDate = chatDate;
    }

    public String getChatTimeLabel() {
        return chatTimeLabel;
    }

    public void setChatTimeLabel(String chatTimeLabel) {
        this.chatTimeLabel = chatTimeLabel;
    }

    public int getReadCheck() {
        return readCheck;
    }

    public void setReadCheck(int readCheck) {
        this.readCheck = readCheck;
    }

    public boolean isMine() {
        return mine;
    }

    public void setMine(boolean mine) {
        this.mine = mine;
    }

    /**
     * 프로필 이미지가 없을 때 기본 아바타에 표시할 첫 글자
     */
    public String getSenderInitial() {
        if (senderNickname == null || senderNickname.trim().length() == 0) {
            return "U";
        }

        return senderNickname.trim().substring(0, 1);
    }

    /**
     * JSP에서 읽음 상태 라벨 출력용
     */
    public boolean isUnread() {
        return readCheck == 1;
    }
}