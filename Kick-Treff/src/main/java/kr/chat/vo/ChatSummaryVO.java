package kr.chat.vo;

/**
 * 채팅 목록 상단 요약 영역용 VO
 */
public class ChatSummaryVO {

    // 전체 채팅방 수
    private int totalRoomCount;

    // 읽지 않은 메시지가 있는 채팅방 수
    private int unreadRoomCount;

    // 전체 읽지 않은 메시지 수
    private int unreadMessageCount;

    // 가장 최근 메시지 시각 라벨
    private String latestTimeLabel;

    public int getTotalRoomCount() {
        return totalRoomCount;
    }

    public void setTotalRoomCount(int totalRoomCount) {
        this.totalRoomCount = totalRoomCount;
    }

    public int getUnreadRoomCount() {
        return unreadRoomCount;
    }

    public void setUnreadRoomCount(int unreadRoomCount) {
        this.unreadRoomCount = unreadRoomCount;
    }

    public int getUnreadMessageCount() {
        return unreadMessageCount;
    }

    public void setUnreadMessageCount(int unreadMessageCount) {
        this.unreadMessageCount = unreadMessageCount;
    }

    public String getLatestTimeLabel() {
        return latestTimeLabel;
    }

    public void setLatestTimeLabel(String latestTimeLabel) {
        this.latestTimeLabel = latestTimeLabel;
    }
}