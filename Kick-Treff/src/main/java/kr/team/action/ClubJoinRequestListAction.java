package kr.team.action;

import java.net.URLEncoder;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubJoinRequestDAO;
import kr.team.vo.ClubJoinRequestVO;
import kr.util.AuthUtil;

/**
 * 신청자 기준 클럽 가입 신청 내역 조회 Action.
 *
 * URL:
 *   /user/team/applications.do
 *
 * QueryString:
 *   status  : 0=전체, 1=신청중, 2=승인됨, 3=거절됨, 4=취소됨
 *   keyword : 클럽명 검색어
 *   page    : 현재 페이지
 */
public class ClubJoinRequestListAction implements Action {

    private static final int PAGE_SIZE = 10;
    private static final int PAGE_BLOCK = 5;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        /*
         * 1. 로그인 체크
         */
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        /*
         * 2. 검색 조건 파라미터 수집
         */
        int selectedStatus = parseStatus(request.getParameter("status"));
        String keyword = trim(request.getParameter("keyword"));
        int currentPage = parseInt(request.getParameter("page"), 1);

        if (currentPage < 1) {
            currentPage = 1;
        }

        /*
         * 3. DAO 조회
         */
        ClubJoinRequestDAO dao = ClubJoinRequestDAO.getInstance();

        /*
         * 상태별 카운트.
         * 2단계 DAO에서 keyword 적용 버전으로 만들었기 때문에,
         * 검색어가 있으면 검색 결과 안에서 상태별 개수를 보여준다.
         */
        Map<Integer, Integer> statusCounts =
                dao.getMyJoinRequestStatusCounts(userNum, keyword);

        int allCount = getCount(statusCounts, 0);
        int pendingCount = getCount(statusCounts, 1);
        int approvedCount = getCount(statusCounts, 2);
        int rejectedCount = getCount(statusCounts, 3);
        int canceledCount = getCount(statusCounts, 4);

        /*
         * 현재 탭 + 검색어 기준 전체 건수
         */
        int totalCount = dao.getMyJoinRequestCount(userNum, selectedStatus, keyword);

        int totalPages = totalCount == 0
                ? 1
                : (int)Math.ceil(totalCount / (double)PAGE_SIZE);

        if (currentPage > totalPages) {
            currentPage = totalPages;
        }

        int startRow = (currentPage - 1) * PAGE_SIZE + 1;
        int endRow = currentPage * PAGE_SIZE;

        List<ClubJoinRequestVO> joinRequestList =
                dao.getMyJoinRequestList(
                        userNum,
                        selectedStatus,
                        keyword,
                        startRow,
                        endRow
                );

        /*
         * 4. 페이지 블록 계산
         */
        int startPage = ((currentPage - 1) / PAGE_BLOCK) * PAGE_BLOCK + 1;
        int endPage = startPage + PAGE_BLOCK - 1;

        if (endPage > totalPages) {
            endPage = totalPages;
        }

        /*
         * 5. JSP에서 링크 만들 때 사용할 query string
         */
        String filterQuery = buildFilterQuery(selectedStatus, keyword);
        String keywordQuery = buildKeywordQuery(keyword);

        /*
         * 6. View에 데이터 전달
         */
        request.setAttribute("joinRequestList", joinRequestList);

        request.setAttribute("selectedStatus", Integer.valueOf(selectedStatus));
        request.setAttribute("keyword", keyword);

        request.setAttribute("totalCount", Integer.valueOf(totalCount));
        request.setAttribute("allCount", Integer.valueOf(allCount));
        request.setAttribute("pendingCount", Integer.valueOf(pendingCount));
        request.setAttribute("approvedCount", Integer.valueOf(approvedCount));
        request.setAttribute("rejectedCount", Integer.valueOf(rejectedCount));
        request.setAttribute("canceledCount", Integer.valueOf(canceledCount));

        request.setAttribute("currentPage", Integer.valueOf(currentPage));
        request.setAttribute("totalPages", Integer.valueOf(totalPages));
        request.setAttribute("startPage", Integer.valueOf(startPage));
        request.setAttribute("endPage", Integer.valueOf(endPage));

        request.setAttribute("filterQuery", filterQuery);
        request.setAttribute("keywordQuery", keywordQuery);

        /*
         * 7. 신청자 기준 가입 신청 내역 JSP로 forward
         */
        return "user/team/applications.jsp";
    }

    private int getCount(Map<Integer, Integer> map, int key) {
        if (map == null) {
            return 0;
        }

        Integer value = map.get(Integer.valueOf(key));
        return value == null ? 0 : value.intValue();
    }

    private int parseStatus(String value) {
        int status = parseInt(value, 0);

        if (status >= 1 && status <= 4) {
            return status;
        }

        return 0;
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private String buildFilterQuery(int status, String keyword) throws Exception {
        StringBuilder sb = new StringBuilder();

        if (status >= 1 && status <= 4) {
            appendParam(sb, "status", String.valueOf(status));
        }

        appendParam(sb, "keyword", keyword);

        return sb.toString();
    }

    private String buildKeywordQuery(String keyword) throws Exception {
        StringBuilder sb = new StringBuilder();

        appendParam(sb, "keyword", keyword);

        return sb.toString();
    }

    private void appendParam(StringBuilder sb, String key, String value) throws Exception {
        if (value == null || value.trim().length() == 0) {
            return;
        }

        if (sb.length() > 0) {
            sb.append("&");
        }

        sb.append(URLEncoder.encode(key, "UTF-8"));
        sb.append("=");
        sb.append(URLEncoder.encode(value.trim(), "UTF-8"));
    }
}