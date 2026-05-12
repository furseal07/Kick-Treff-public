package kr.team.action;

import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubJoinRequestDAO;
import kr.team.vo.ClubJoinRequestVO;
import kr.util.AuthUtil;

/**
 * 클럽장 기준 클럽 가입 신청 관리 목록 Action.
 *
 * URL 예정:
 *   /user/team/applications/manage.do
 *
 * QueryString:
 *   status  : 0=전체, 1=신청중, 2=승인됨, 3=거절됨, 4=취소됨
 *             값이 없으면 기본값 1(PENDING)
 *   keyword : 신청자 닉네임 또는 아이디 검색어
 *   page    : 현재 페이지
 */
public class ClubJoinRequestManageAction implements Action {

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

        int leaderUserNum = AuthUtil.getLoginUserNum(request);

        if (leaderUserNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        ClubJoinRequestDAO dao = ClubJoinRequestDAO.getInstance();

        /*
         * 2. 클럽장 권한 체크
         *
         * getLeaderClubNum()은 다음 둘 중 하나를 만족하면 club_num을 반환한다.
         * - clubs.user_num = 로그인 사용자
         * - clubs_member.role = 2 and status = 1
         */
        int leaderClubNum = dao.getLeaderClubNum(leaderUserNum);

        if (leaderClubNum <= 0) {
            request.setAttribute("alertMsg", "클럽장만 가입 신청을 관리할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        /*
         * 3. 검색 조건 수집
         *
         * 클럽장 관리 화면은 기본값이 PENDING이다.
         * 신청자 기준 내역 화면은 기본값 전체였지만,
         * 관리 화면은 미처리 건을 먼저 보여주는 게 요구사항과 맞다.
         */
        int selectedStatus = parseStatusForManage(request.getParameter("status"));
        String keyword = trim(request.getParameter("keyword"));
        int currentPage = parseInt(request.getParameter("page"), 1);

        if (currentPage < 1) {
            currentPage = 1;
        }

        /*
         * 4. 상태별 카운트 조회
         *
         * keyword가 있으면 검색 결과 안에서 상태별 개수를 보여준다.
         */
        Map<Integer, Integer> statusCounts =
                dao.getLeaderJoinRequestStatusCounts(leaderUserNum, keyword);

        int allCount = getCount(statusCounts, 0);
        int pendingCount = getCount(statusCounts, 1);
        int approvedCount = getCount(statusCounts, 2);
        int rejectedCount = getCount(statusCounts, 3);
        int canceledCount = getCount(statusCounts, 4);

        /*
         * 5. 현재 필터 기준 전체 건수 조회
         */
        int totalCount =
                dao.getLeaderJoinRequestCount(
                        leaderUserNum,
                        selectedStatus,
                        keyword
                );

        int totalPages = totalCount == 0
                ? 1
                : (int)Math.ceil(totalCount / (double)PAGE_SIZE);

        if (currentPage > totalPages) {
            currentPage = totalPages;
        }

        int startRow = (currentPage - 1) * PAGE_SIZE + 1;
        int endRow = currentPage * PAGE_SIZE;

        /*
         * 6. 목록 조회
         */
        List<ClubJoinRequestVO> joinRequestList =
                dao.getLeaderJoinRequestList(
                        leaderUserNum,
                        selectedStatus,
                        keyword,
                        startRow,
                        endRow
                );

        /*
         * 7. 페이지 블록 계산
         */
        int startPage = ((currentPage - 1) / PAGE_BLOCK) * PAGE_BLOCK + 1;
        int endPage = startPage + PAGE_BLOCK - 1;

        if (endPage > totalPages) {
            endPage = totalPages;
        }

        /*
         * 8. JSP 전달값
         */
        request.setAttribute("leaderClubNum", Integer.valueOf(leaderClubNum));

        request.setAttribute("joinRequestList", joinRequestList);
        request.setAttribute("selectedStatus", Integer.valueOf(selectedStatus));
        request.setAttribute("keyword", keyword);

        request.setAttribute("totalCount", Integer.valueOf(totalCount));
        request.setAttribute("allCount", Integer.valueOf(allCount));
        request.setAttribute("pendingCount", Integer.valueOf(pendingCount));
        request.setAttribute("approvedCount", Integer.valueOf(approvedCount));
        request.setAttribute("rejectedCount", Integer.valueOf(rejectedCount));
        request.setAttribute("canceledCount", Integer.valueOf(canceledCount));
        /*
         * 사이드바 가입 신청 관리 뱃지용.
         */
        request.setAttribute("pendingJoinCount", Integer.valueOf(pendingCount));

        request.setAttribute("currentPage", Integer.valueOf(currentPage));
        request.setAttribute("totalPages", Integer.valueOf(totalPages));
        request.setAttribute("startPage", Integer.valueOf(startPage));
        request.setAttribute("endPage", Integer.valueOf(endPage));

        /*
         * JSP는 다음 단계에서 생성한다.
         */
        return "user/team/manage-applications.jsp";
    }

    private int getCount(Map<Integer, Integer> map, int key) {
        if (map == null) {
            return 0;
        }

        Integer value = map.get(Integer.valueOf(key));
        return value == null ? 0 : value.intValue();
    }

    /**
     * 클럽장 관리 화면의 기본 필터는 PENDING.
     *
     * status 파라미터가 없거나 잘못되면 1(PENDING)을 반환한다.
     * 단, status=0은 전체 보기로 허용한다.
     */
    private int parseStatusForManage(String value) {
        if (value == null || value.trim().length() == 0) {
            return 1;
        }

        int status = parseInt(value, 1);

        if (status >= 0 && status <= 4) {
            return status;
        }

        return 1;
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
}