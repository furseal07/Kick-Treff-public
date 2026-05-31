package kr.team.action;

import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubMemberManageDAO;
import kr.team.vo.ClubMemberManageVO;
import kr.util.AuthUtil;

/**
 * 클럽장 기준 클럽 선수 관리 목록 Action.
 *
 * URL 예정:
 *   /user/team/members.do
 *
 * QueryString:
 *   status  : 0=전체, 1=활동중, 2=탈퇴, 3=강퇴
 *             값이 없으면 기본값 1(활동중)
 *   keyword : 닉네임 / 아이디 / 이름 검색어
 *   page    : 현재 페이지
 */
public class ClubMemberManageAction implements Action {

    private static final int PAGE_SIZE = 20;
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

        ClubMemberManageDAO dao = ClubMemberManageDAO.getInstance();

        /*
         * 2. 클럽장 권한 체크
         *
         * getLeaderClubNum()은 다음 둘 중 하나를 만족하면 club_num을 반환한다.
         * - clubs.user_num = 로그인 사용자
         * - clubs_member.role = 2 and status = 1
         */
        int clubNum = dao.getLeaderClubNum(leaderUserNum);

        if (clubNum <= 0) {
            request.setAttribute("alertMsg", "클럽장만 선수 관리를 이용할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        /*
         * 3. 검색 조건 수집
         *
         * 선수 관리 화면은 기본값이 활동중이다.
         * 탈퇴/강퇴 이력은 필요할 때만 필터로 확인한다.
         */
        int selectedStatus = parseStatusForManage(request.getParameter("status"));
        String keyword = trim(request.getParameter("keyword"));
        int currentPage = parseInt(request.getParameter("page"), 1);

        if (currentPage < 1) {
            currentPage = 1;
        }

        /*
         * 4. 클럽 기본 정보
         */
        String clubName = dao.getClubName(leaderUserNum, clubNum);

        /*
         * 5. 상태별 카운트 조회
         *
         * keyword가 있으면 검색 결과 기준으로 상태별 개수를 보여준다.
         */
        Map<Integer, Integer> statusCounts =
                dao.getClubMemberStatusCounts(
                        leaderUserNum,
                        clubNum,
                        keyword
                );

        int allCount = getCount(statusCounts, 0);
        int activeCount = getCount(statusCounts, 1);
        int leftCount = getCount(statusCounts, 2);
        int kickedCount = getCount(statusCounts, 3);

        /*
         * 6. 현재 필터 기준 전체 건수 조회
         */
        int totalCount =
                dao.getClubMemberCount(
                        leaderUserNum,
                        clubNum,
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
         * 7. 선수 목록 조회
         */
        List<ClubMemberManageVO> memberList =
                dao.getClubMemberList(
                        leaderUserNum,
                        clubNum,
                        selectedStatus,
                        keyword,
                        startRow,
                        endRow
                );

        /*
         * 8. 페이지 블록 계산
         */
        int startPage = ((currentPage - 1) / PAGE_BLOCK) * PAGE_BLOCK + 1;
        int endPage = startPage + PAGE_BLOCK - 1;

        if (endPage > totalPages) {
            endPage = totalPages;
        }

        /*
         * 9. View 전달값
         */
        request.setAttribute("clubNum", Integer.valueOf(clubNum));
        request.setAttribute("clubName", clubName);

        request.setAttribute("memberList", memberList);
        request.setAttribute("selectedStatus", Integer.valueOf(selectedStatus));
        request.setAttribute("keyword", keyword);

        request.setAttribute("totalCount", Integer.valueOf(totalCount));
        request.setAttribute("allCount", Integer.valueOf(allCount));
        request.setAttribute("activeCount", Integer.valueOf(activeCount));
        request.setAttribute("leftCount", Integer.valueOf(leftCount));
        request.setAttribute("kickedCount", Integer.valueOf(kickedCount));

        request.setAttribute("currentPage", Integer.valueOf(currentPage));
        request.setAttribute("totalPages", Integer.valueOf(totalPages));
        request.setAttribute("startPage", Integer.valueOf(startPage));
        request.setAttribute("endPage", Integer.valueOf(endPage));
        request.setAttribute("clubNum", clubNum);
        /*
         * JSP는 다음 단계에서 생성한다.
         */
        return "user/team/manage-members.jsp";
    }

    private int getCount(Map<Integer, Integer> map, int key) {
        if (map == null) {
            return 0;
        }

        Integer value = map.get(Integer.valueOf(key));
        return value == null ? 0 : value.intValue();
    }

    /**
     * 클럽 선수 관리 화면의 기본 필터는 활동중.
     *
     * status 파라미터가 없거나 잘못되면 1(ACTIVE)을 반환한다.
     * 단, status=0은 전체 보기로 허용한다.
     */
    private int parseStatusForManage(String value) {
        if (value == null || value.trim().length() == 0) {
            return 1;
        }

        int status = parseInt(value, 1);

        if (status >= 0 && status <= 3) {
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