package kr.player.vo;

/**
 * 선수 찾기 검색 조건 VO
 *
 * Action에서 파라미터를 정리한 뒤 DAO에 넘길 때 사용한다.
 */
public class PlayerSearchConditionVO {

    private int loginUserNum;

    // 검색어: 닉네임, 아이디, 클럽명
    private String keyword;

    // 포지션: GK, DF, MF, FW
    private String position;

    // 티어: UNRANKED, BRONZE, SILVER, GOLD, PLATINUM, DIAMOND
    private String tier;

    // 소속 상태: all, club, free
    private String clubStatus;

    // 정렬: latest, name, tier, goal
    private String sort;

    // 페이징
    private int startRow;
    private int endRow;

    public int getLoginUserNum() {
        return loginUserNum;
    }

    public void setLoginUserNum(int loginUserNum) {
        this.loginUserNum = loginUserNum;
    }

    public String getKeyword() {
        return keyword;
    }

    public void setKeyword(String keyword) {
        this.keyword = keyword;
    }

    public String getPosition() {
        return position;
    }

    public void setPosition(String position) {
        this.position = position;
    }

    public String getTier() {
        return tier;
    }

    public void setTier(String tier) {
        this.tier = tier;
    }

    public String getClubStatus() {
        return clubStatus;
    }

    public void setClubStatus(String clubStatus) {
        this.clubStatus = clubStatus;
    }

    public String getSort() {
        return sort;
    }

    public void setSort(String sort) {
        this.sort = sort;
    }

    public int getStartRow() {
        return startRow;
    }

    public void setStartRow(int startRow) {
        this.startRow = startRow;
    }

    public int getEndRow() {
        return endRow;
    }

    public void setEndRow(int endRow) {
        this.endRow = endRow;
    }

    public boolean hasKeyword() {
        return keyword != null && keyword.trim().length() > 0;
    }

    public boolean hasPosition() {
        return position != null && position.trim().length() > 0;
    }

    public boolean hasTier() {
        return tier != null && tier.trim().length() > 0;
    }

    public boolean isClubOnly() {
        return "club".equals(clubStatus);
    }

    public boolean isFreeOnly() {
        return "free".equals(clubStatus);
    }
}