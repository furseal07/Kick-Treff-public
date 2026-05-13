package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubLeaveDAO;
import kr.team.vo.ClubLeaveInfoVO;
import kr.util.AuthUtil;

/**
 * 클럽 탈퇴 화면 Action.
 *
 * URL 예정:
 *   /user/team/leave.do
 *
 * 처리:
 *   1. 로그인 체크
 *   2. 현재 활동중인 소속 클럽 조회
 *   3. 탈퇴 가능 여부 판단용 정보 조회
 *   4. 예정/진행 매치 참석 확정 목록 조회
 *   5. JSP로 forward
 */
public class ClubLeaveFormAction implements Action {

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
         * 2. 탈퇴 화면 정보 조회
         */
        ClubLeaveDAO dao = ClubLeaveDAO.getInstance();

        ClubLeaveInfoVO leaveInfo = dao.getLeaveInfo(userNum);

        /*
         * 3. 현재 소속 클럽이 없는 경우
         */
        if (leaveInfo == null) {
            request.setAttribute("alertMsg", "현재 소속된 클럽이 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/com/team/list.do");
            return "common/alert.jsp";
        }

        /*
         * 4. View 전달값
         *
         * leaveInfo 내부에 다음 정보가 포함된다.
         * - 클럽 정보
         * - 내 멤버 상태/역할
         * - 팀장 정보
         * - 활동중 팀원 수
         * - 예정/진행 매치 참석 확정 목록
         */
        request.setAttribute("leaveInfo", leaveInfo);

        /*
         * JSP에서 직접 쓰기 편하게 별도 전달.
         */
        request.setAttribute("upcomingMatchList", leaveInfo.getUpcomingMatchList());
        request.setAttribute("upcomingMatchCount", Integer.valueOf(leaveInfo.getUpcomingMatchCount()));

        /*
         * JSP는 다음 단계에서 만든다.
         */
        return "user/team/leave.jsp";
    }
}