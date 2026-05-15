package kr.teamboard.action;

import java.util.HashSet;
import java.util.List;
import java.util.Set;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.vo.ClubBoardCommentVO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 상세 조회 Action
 *
 * URL:
 * - /user/team/board/detail.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 접근 가능
 *
 * 기능:
 * - 게시글 상세 조회
 * - 조회수 증가
 * - 세션 기준 중복 조회수 증가 방지
 * - 댓글 목록 조회
 * - 본인 글 여부 판단
 *
 * 삭제 정책:
 * - 팀 게시판은 물리 삭제
 * - status 조건 사용 안 함
 */
public class ClubBoardDetailAction implements Action {

    private static final String VIEWED_BOARD_SESSION_KEY = "clubBoardViewedSet";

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

        // 5. 세션 기준 조회수 중복 증가 방지
        if (!hasViewed(request, boardNum)) {
            dao.increaseViewCount(boardNum);
            markViewed(request, boardNum);

            // 증가된 조회수를 화면에 반영
            board.setViewCount(board.getViewCount() + 1);
        }

        // 6. 댓글 목록 조회
        List<ClubBoardCommentVO> commentList = dao.getCommentList(boardNum);

        // 7. 로그인 사용자의 팀 역할 및 권한 판단
        int memberRole = dao.getMemberRole(clubNum, userNum);
        boolean leader = memberRole == ClubBoardDAO.ROLE_LEADER;
        boolean writer = board.getUserNum() == userNum;

        // 8. JSP 전달값
        request.setAttribute("board", board);
        request.setAttribute("commentList", commentList);
        request.setAttribute("loginUserNum", Integer.valueOf(userNum));

        request.setAttribute("clubNum", Integer.valueOf(clubNum));
        request.setAttribute("clubName", board.getClubName());

        request.setAttribute("memberRole", Integer.valueOf(memberRole));
        request.setAttribute("isLeader", Boolean.valueOf(leader));
        request.setAttribute("isWriter", Boolean.valueOf(writer));

        request.setAttribute("currentCategory", Integer.valueOf(board.getCategory()));

        request.setAttribute(
                "listUrl",
                request.getContextPath()
                        + "/user/team/board/list.do?club_num="
                        + clubNum
                        + "&category="
                        + board.getCategory());

        request.setAttribute(
                "updateUrl",
                request.getContextPath()
                        + "/user/team/board/updateForm.do?club_num="
                        + clubNum
                        + "&board_num="
                        + boardNum);

        request.setAttribute(
                "deleteUrl",
                request.getContextPath()
                        + "/user/team/board/delete.do?club_num="
                        + clubNum
                        + "&board_num="
                        + boardNum);

        request.setAttribute(
                "commentWriteUrl",
                request.getContextPath()
                        + "/user/team/board/comment/write.do");

        request.setAttribute(
                "commentDeleteUrl",
                request.getContextPath()
                        + "/user/team/board/comment/delete.do");

        // 신고 기능은 나중에 CS 신고 Action과 연결
        request.setAttribute(
                "reportPostUrl",
                request.getContextPath()
                        + "/user/cs/report/writeForm.do?target_type=1&target_id="
                        + boardNum);

        return "user/team/board/detail.jsp";
    }

    /**
     * 현재 세션에서 해당 게시글을 이미 조회했는지 확인.
     */
    @SuppressWarnings("unchecked")
    private boolean hasViewed(HttpServletRequest request, int boardNum) {
        HttpSession session = request.getSession();

        Set<Integer> viewedSet =
                (Set<Integer>) session.getAttribute(VIEWED_BOARD_SESSION_KEY);

        if (viewedSet == null) {
            return false;
        }

        return viewedSet.contains(Integer.valueOf(boardNum));
    }

    /**
     * 현재 세션에 조회한 게시글 번호 저장.
     */
    @SuppressWarnings("unchecked")
    private void markViewed(HttpServletRequest request, int boardNum) {
        HttpSession session = request.getSession();

        Set<Integer> viewedSet =
                (Set<Integer>) session.getAttribute(VIEWED_BOARD_SESSION_KEY);

        if (viewedSet == null) {
            viewedSet = new HashSet<Integer>();
            session.setAttribute(VIEWED_BOARD_SESSION_KEY, viewedSet);
        }

        viewedSet.add(Integer.valueOf(boardNum));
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