package kr.player.action;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.player.dao.PlayerDAO;
import kr.player.vo.PlayerListVO;
import kr.player.vo.PlayerSearchConditionVO;
import kr.player.vo.PlayerSummaryVO;
import kr.util.AuthUtil;

/**
 * 사용자 대시보드 - 선수 찾기 Action
 *
 * URL:
 * /user/player/find.do
 *
 * 담당 기능:
 * - 로그인 검증
 * - 심판/관리자 접근 차단
 * - 선수 목록 조회
 * - 닉네임/아이디/클럽명 검색
 * - 포지션 필터
 * - 티어 필터
 * - 소속 상태 필터
 * - 정렬
 * - 20건 페이징
 */
public class PlayerFindAction implements Action {

    private static final int ROW_COUNT = 20;
    private static final int PAGE_COUNT = 5;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        // 1. 로그인 검증
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        PlayerDAO dao = PlayerDAO.getInstance();

        // 2. 선수 찾기 접근 가능 사용자 검증
        // ACTIVE 상태의 일반 회원/클럽장만 허용
        // 심판 role=3, 관리자 role=9 제외
        if (!dao.isPlayerFindAllowedUser(userNum)) {
            request.setAttribute("alertMsg", "선수 찾기는 일반 회원과 클럽장만 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        // 3. 요청 파라미터 정리
        String keyword = trimToNull(request.getParameter("keyword"));
        String position = normalizePosition(request.getParameter("position"));
        String tier = normalizeTier(request.getParameter("tier"));
        String clubStatus = normalizeClubStatus(request.getParameter("clubStatus"));
        String sort = normalizeSort(request.getParameter("sort"));

        int currentPage = parsePositiveInt(request.getParameter("pageNum"), 1);

        // 4. 검색 조건 VO 구성
        PlayerSearchConditionVO condition = new PlayerSearchConditionVO();

        condition.setLoginUserNum(userNum);
        condition.setKeyword(keyword);
        condition.setPosition(position);
        condition.setTier(tier);
        condition.setClubStatus(clubStatus);
        condition.setSort(sort);

        // 5. 총 개수 조회
        int totalCount = dao.getPlayerCount(condition);

        // 6. 전체 페이지 계산
        int totalPage = (int)Math.ceil(totalCount / (double)ROW_COUNT);

        if (totalPage < 1) {
            totalPage = 1;
        }

        if (currentPage > totalPage) {
            currentPage = totalPage;
        }

        // 7. Oracle ROWNUM 페이징 범위 계산
        int startRow = (currentPage - 1) * ROW_COUNT + 1;
        int endRow = currentPage * ROW_COUNT;

        condition.setStartRow(startRow);
        condition.setEndRow(endRow);

        // 8. 선수 목록 조회
        List<PlayerListVO> players = dao.getPlayerList(condition);

        // 9. 상단 요약 정보 조회
        PlayerSummaryVO summary = dao.getSummary(userNum);

        // 10. 페이지 번호 블록 계산
        int startPage = ((currentPage - 1) / PAGE_COUNT) * PAGE_COUNT + 1;
        int endPage = startPage + PAGE_COUNT - 1;

        if (endPage > totalPage) {
            endPage = totalPage;
        }

        List<Integer> pageNumbers = new ArrayList<Integer>();

        for (int i = startPage; i <= endPage; i++) {
            pageNumbers.add(i);
        }

        // 11. 페이징 링크에 유지할 검색/필터 쿼리
        String queryBase = buildQueryBase(keyword, position, tier, clubStatus, sort);

        // 12. JSP 전달 데이터
        request.setAttribute("players", players);
        request.setAttribute("summary", summary);

        request.setAttribute("totalCount", totalCount);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPage", totalPage);
        request.setAttribute("startPage", startPage);
        request.setAttribute("endPage", endPage);
        request.setAttribute("pageNumbers", pageNumbers);

        request.setAttribute("queryBase", queryBase);

        request.setAttribute("pKeyword", keyword);
        request.setAttribute("pPosition", position);
        request.setAttribute("pTier", tier);
        request.setAttribute("pClubStatus", clubStatus);
        request.setAttribute("pSort", sort);

        request.setAttribute("loginUserNum", userNum);

        return "user/player/find.jsp";
    }

    /**
     * 공백 검색어는 null 처리
     */
    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }

        String trimmed = value.trim();

        if (trimmed.length() == 0) {
            return null;
        }

        return trimmed;
    }

    /**
     * 포지션 파라미터 정리
     *
     * 허용값:
     * - GK
     * - DF
     * - MF
     * - FW
     */
    private String normalizePosition(String value) {
        if ("GK".equals(value)) {
            return "GK";
        }

        if ("DF".equals(value)) {
            return "DF";
        }

        if ("MF".equals(value)) {
            return "MF";
        }

        if ("FW".equals(value)) {
            return "FW";
        }

        return "";
    }

    /**
     * 티어 파라미터 정리
     *
     * 허용값:
     * - UNRANKED
     * - BRONZE
     * - SILVER
     * - GOLD
     * - PLATINUM
     * - DIAMOND
     */
    private String normalizeTier(String value) {
        if ("UNRANKED".equals(value)) {
            return "UNRANKED";
        }

        if ("BRONZE".equals(value)) {
            return "BRONZE";
        }

        if ("SILVER".equals(value)) {
            return "SILVER";
        }

        if ("GOLD".equals(value)) {
            return "GOLD";
        }

        if ("PLATINUM".equals(value)) {
            return "PLATINUM";
        }

        if ("DIAMOND".equals(value)) {
            return "DIAMOND";
        }

        return "";
    }

    /**
     * 소속 상태 파라미터 정리
     *
     * 허용값:
     * - all
     * - club
     * - free
     */
    private String normalizeClubStatus(String value) {
        if ("club".equals(value)) {
            return "club";
        }

        if ("free".equals(value)) {
            return "free";
        }

        return "all";
    }

    /**
     * 정렬 파라미터 정리
     *
     * 허용값:
     * - latest : 가입일 최신순
     * - name   : 닉네임순
     * - tier   : 티어 점수순
     * - goal   : 골 많은 순
     */
    private String normalizeSort(String value) {
        if ("name".equals(value)) {
            return "name";
        }

        if ("tier".equals(value)) {
            return "tier";
        }

        if ("goal".equals(value)) {
            return "goal";
        }

        return "latest";
    }

    /**
     * pageNum 파라미터 안전 변환
     */
    private int parsePositiveInt(String value, int defaultValue) {
        try {
            int parsed = Integer.parseInt(value);

            if (parsed > 0) {
                return parsed;
            }

            return defaultValue;

        } catch (Exception e) {
            return defaultValue;
        }
    }

    /**
     * 페이징 링크에 붙일 공통 쿼리 문자열 생성
     *
     * 예:
     * keyword=강남&position=FW&tier=GOLD&clubStatus=club&sort=tier
     */
    private String buildQueryBase(
            String keyword,
            String position,
            String tier,
            String clubStatus,
            String sort) {

        StringBuilder query = new StringBuilder();

        query.append("sort=").append(url(sort == null ? "latest" : sort));

        if (keyword != null && keyword.length() > 0) {
            query.append("&keyword=").append(url(keyword));
        }

        if (position != null && position.length() > 0) {
            query.append("&position=").append(url(position));
        }

        if (tier != null && tier.length() > 0) {
            query.append("&tier=").append(url(tier));
        }

        if (clubStatus != null && !"all".equals(clubStatus)) {
            query.append("&clubStatus=").append(url(clubStatus));
        }

        return query.toString();
    }

    /**
     * URL 인코딩
     */
    private String url(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}