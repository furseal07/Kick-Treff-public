package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.util.ClubBoardFileUtil;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 글 삭제 처리 Action
 *
 * URL:
 * - /user/team/board/delete.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 가능
 * - 게시글 작성자 본인만 가능
 *
 * 삭제 정책:
 * - 팀 게시판은 soft delete가 아니라 물리 삭제
 * - 댓글 먼저 DELETE
 * - 게시글 DELETE
 * - 첨부 이미지 파일 삭제
 *
 * 주의:
 * - 팀장도 타인의 글은 삭제할 수 없음
 */
public class ClubBoardDeleteAction implements Action {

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
        int category = board.getCategory();

        // URL의 club_num 조작 방지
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
        // 팀장도 타인 글 삭제 불가
        String writerDenied = ClubBoardActionSupport.requireBoardWriter(
                request,
                board,
                userNum);

        if (writerDenied != null) {
            return writerDenied;
        }

        // 6. DB 물리 삭제
        // DAO 내부에서 comments 먼저 DELETE 후 post DELETE 처리한다.
        int result = dao.deleteBoard(
                boardNum,
                userNum,
                clubNum);

        if (result <= 0) {
            return ClubBoardActionSupport.alert(
                    request,
                    "게시글 삭제 권한이 없거나 삭제할 게시글이 없습니다.",
                    request.getContextPath()
                            + "/user/team/board/detail.do?club_num="
                            + clubNum
                            + "&board_num="
                            + boardNum);
        }

        // 7. DB 삭제 성공 후 첨부 이미지 파일 삭제
        // 파일 삭제 실패가 DB 삭제를 되돌리면 안 되므로 DB 삭제 후 처리한다.
        ClubBoardFileUtil.removeBoardImages(
                request,
                board.getImage1(),
                board.getImage2(),
                board.getImage3());

        // 8. 목록으로 이동
        return "redirect:/user/team/board/list.do?club_num="
                + clubNum
                + "&category="
                + category;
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