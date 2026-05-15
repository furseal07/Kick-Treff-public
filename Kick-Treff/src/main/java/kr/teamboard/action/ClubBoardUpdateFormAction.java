package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 글 수정 폼 Action
 *
 * URL:
 * - /user/team/board/updateForm.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 가능
 * - 게시글 작성자 본인만 가능
 *
 * 수정 가능:
 * - 제목
 * - 본문
 * - 첨부 이미지
 *
 * 수정 불가:
 * - 카테고리
 * - 작성자
 * - 작성일
 *
 * 삭제 정책:
 * - 팀 게시판은 물리 삭제
 * - status 사용 안 함
 */
public class ClubBoardUpdateFormAction implements Action {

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

        // 2. 게시글 번호 확인
        int boardNum = ClubBoardActionSupport.parseInt(
                request.getParameter("board_num"),
                0);

        int requestClubNum = ClubBoardActionSupport.parseInt(
                request.getParameter("club_num"),
                0);

        if (boardNum <= 0) {
            return ClubBoardActionSupport.alert(
                    request,
                    "잘못된 게시글 접근입니다.",
                    getFallbackListUrl(request, requestClubNum));
        }

        // 3. 게시글 조회
        ClubBoardVO board = dao.getBoard(boardNum);

        if (board == null) {
            return ClubBoardActionSupport.alert(
                    request,
                    "존재하지 않는 게시글입니다.",
                    getFallbackListUrl(request, requestClubNum));
        }

        int clubNum = board.getClubNum();

        // URL의 club_num이 조작된 경우 방지
        if (requestClubNum > 0 && requestClubNum != clubNum) {
            return ClubBoardActionSupport.alert(
                    request,
                    "해당 클럽의 게시글이 아닙니다.",
                    request.getContextPath()
                            + "/user/team/board/list.do?club_num="
                            + requestClubNum);
        }

        // 4. 클럽 소속 여부 체크
        String denied = ClubBoardActionSupport.requireClubMember(
                request,
                dao,
                clubNum,
                userNum);

        if (denied != null) {
            return denied;
        }

        // 5. 작성자 본인 여부 체크
        String writerDenied = ClubBoardActionSupport.requireBoardWriter(
                request,
                board,
                userNum);

        if (writerDenied != null) {
            return writerDenied;
        }

        // 6. 사용자 역할 조회
        int memberRole = dao.getMemberRole(clubNum, userNum);
        boolean leader = memberRole == ClubBoardDAO.ROLE_LEADER;

        // 7. JSP 전달값
        request.setAttribute("mode", "update");
        request.setAttribute("board", board);

        request.setAttribute("clubNum", Integer.valueOf(clubNum));
        request.setAttribute("clubName", board.getClubName());

        request.setAttribute("memberRole", Integer.valueOf(memberRole));
        request.setAttribute("isLeader", Boolean.valueOf(leader));
        request.setAttribute("isWriter", Boolean.TRUE);

        request.setAttribute("currentCategory", Integer.valueOf(board.getCategory()));

        request.setAttribute(
                "formAction",
                request.getContextPath() + "/user/team/board/update.do");

        request.setAttribute(
                "cancelUrl",
                request.getContextPath()
                        + "/user/team/board/detail.do?club_num="
                        + clubNum
                        + "&board_num="
                        + boardNum);

        request.setAttribute(
                "listUrl",
                request.getContextPath()
                        + "/user/team/board/list.do?club_num="
                        + clubNum
                        + "&category="
                        + board.getCategory());

        return "user/team/board/form.jsp";
    }

    /**
     * 게시글 번호가 잘못되었거나 존재하지 않을 때 돌아갈 URL.
     */
    private String getFallbackListUrl(
            HttpServletRequest request,
            int clubNum) {

        if (clubNum > 0) {
            return request.getContextPath()
                    + "/user/team/board/list.do?club_num="
                    + clubNum;
        }

        return request.getContextPath() + "/user/team/list.do";
    }
}