package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 글 작성 폼 Action
 *
 * URL:
 * - /user/team/board/writeForm.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 가능
 *
 * 공지사항 작성:
 * - 팀장만 가능
 *
 * 삭제 정책:
 * - 팀 게시판은 물리 삭제
 * - status 사용 안 함
 */
public class ClubBoardWriteFormAction implements Action {

    @Override
    public String execute(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        // 1. 로그인 체크
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = ClubBoardActionSupport.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        ClubBoardDAO dao = ClubBoardDAO.getInstance();

        // 2. 클럽 번호 결정
        int clubNum = ClubBoardActionSupport.resolveClubNum(
                request,
                dao,
                userNum);

        // 3. 클럽 소속 여부 체크
        String denied = ClubBoardActionSupport.requireClubMember(
                request,
                dao,
                clubNum,
                userNum);

        if (denied != null) {
            return denied;
        }

        // 4. 작성 카테고리 결정
        // 기본값은 자유 게시글로 둔다.
        int category = ClubBoardActionSupport.parseWriteCategory(
                request.getParameter("category"));

        // 5. 공지사항 작성 권한 체크
        String noticeDenied = ClubBoardActionSupport.requireNoticeWritePermission(
                request,
                dao,
                clubNum,
                userNum,
                category);

        if (noticeDenied != null) {
            return noticeDenied;
        }

        // 6. 클럽 정보, 사용자 역할 조회
        String clubName = dao.getClubName(clubNum);
        int memberRole = dao.getMemberRole(clubNum, userNum);
        boolean leader = memberRole == ClubBoardDAO.ROLE_LEADER;

        // 7. 작성 폼에서 사용할 빈 VO
        ClubBoardVO board = new ClubBoardVO();
        board.setClubNum(clubNum);
        board.setUserNum(userNum);
        board.setCategory(category);

        // 8. JSP 전달값
        request.setAttribute("mode", "write");
        request.setAttribute("board", board);

        request.setAttribute("clubNum", Integer.valueOf(clubNum));
        request.setAttribute("clubName", clubName);

        request.setAttribute("memberRole", Integer.valueOf(memberRole));
        request.setAttribute("isLeader", Boolean.valueOf(leader));

        request.setAttribute("currentCategory", Integer.valueOf(category));

        request.setAttribute(
                "formAction",
                request.getContextPath() + "/user/team/board/write.do");

        request.setAttribute(
                "cancelUrl",
                request.getContextPath()
                        + "/user/team/board/list.do?club_num="
                        + clubNum
                        + "&category="
                        + category);

        return "user/team/board/form.jsp";
    }
}