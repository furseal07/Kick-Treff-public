package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 댓글 삭제 처리 Action
 *
 * URL:
 * - /user/team/board/comment/delete.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 가능
 * - 댓글 작성자 본인만 가능
 *
 * 삭제 정책:
 * - 팀 게시판 댓글은 soft delete가 아니라 물리 삭제
 * - comments.status 사용 안 함
 * - DELETE FROM comments
 *
 * 주의:
 * - 팀장도 타인의 댓글은 삭제할 수 없음
 */
public class ClubBoardCommentDeleteAction implements Action {

    @Override
    public String execute(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        // 1. 로그인 체크
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = ClubBoardActionSupport.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        // 2. POST 요청만 허용
        if (!"POST".equalsIgnoreCase(request.getMethod())) {
            return ClubBoardActionSupport.alert(
                    request,
                    "잘못된 요청입니다.",
                    request.getContextPath() + "/user/team/board/list.do");
        }

        ClubBoardDAO dao = ClubBoardDAO.getInstance();

        // 3. 댓글 번호 확인
        int commentNum = ClubBoardActionSupport.parseInt(
                request.getParameter("comment_num"),
                0);

        int boardNum = ClubBoardActionSupport.parseInt(
                request.getParameter("board_num"),
                0);

        int requestClubNum = ClubBoardActionSupport.parseInt(
                request.getParameter("club_num"),
                0);

        if (commentNum <= 0) {
            return ClubBoardActionSupport.alert(
                    request,
                    "잘못된 댓글 접근입니다.",
                    getFallbackUrl(request, requestClubNum, boardNum));
        }

        // board_num이 전달되지 않은 경우 댓글 번호로 게시글 번호 조회
        if (boardNum <= 0) {
            boardNum = dao.getCommentBoardNum(commentNum);
        }

        if (boardNum <= 0) {
            return ClubBoardActionSupport.alert(
                    request,
                    "삭제할 댓글을 찾을 수 없습니다.",
                    getFallbackUrl(request, requestClubNum, 0));
        }

        // 4. 게시글 조회
        ClubBoardVO board = dao.getBoard(boardNum);

        if (board == null) {
            return ClubBoardActionSupport.alert(
                    request,
                    "댓글이 속한 게시글이 존재하지 않습니다.",
                    getFallbackUrl(request, requestClubNum, 0));
        }

        int clubNum = board.getClubNum();

        // URL 또는 hidden 값의 club_num 조작 방지
        if (requestClubNum > 0 && requestClubNum != clubNum) {
            return ClubBoardActionSupport.alert(
                    request,
                    "해당 클럽의 댓글이 아닙니다.",
                    request.getContextPath()
                            + "/user/team/board/list.do?club_num="
                            + requestClubNum);
        }

        // 5. 클럽 소속 여부 체크
        String denied = ClubBoardActionSupport.requireClubMember(
                request,
                dao,
                clubNum,
                userNum);

        if (denied != null) {
            return denied;
        }

        // 6. 댓글 물리 삭제
        // DAO 조건:
        // - comment_num 일치
        // - board_num 일치
        // - user_num 일치
        // - club_num 일치
        //
        // 즉, 댓글 작성자 본인만 삭제 가능.
        int result = dao.deleteComment(
                commentNum,
                boardNum,
                userNum,
                clubNum);

        if (result <= 0) {
            return ClubBoardActionSupport.alert(
                    request,
                    "댓글 삭제 권한이 없거나 삭제할 댓글이 없습니다.",
                    request.getContextPath()
                            + "/user/team/board/detail.do?club_num="
                            + clubNum
                            + "&board_num="
                            + boardNum);
        }

        // 7. 삭제 후 상세 페이지로 이동
        return "redirect:/user/team/board/detail.do?club_num="
                + clubNum
                + "&board_num="
                + boardNum;
    }

    /**
     * 오류 상황에서 돌아갈 URL.
     */
    private String getFallbackUrl(
            HttpServletRequest request,
            int clubNum,
            int boardNum) {

        if (clubNum > 0 && boardNum > 0) {
            return request.getContextPath()
                    + "/user/team/board/detail.do?club_num="
                    + clubNum
                    + "&board_num="
                    + boardNum;
        }

        if (clubNum > 0) {
            return request.getContextPath()
                    + "/user/team/board/list.do?club_num="
                    + clubNum;
        }

        return request.getContextPath() + "/user/team/list.do";
    }
}