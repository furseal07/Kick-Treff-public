package kr.teamboard.action;

import jakarta.servlet.http.HttpServletRequest;

import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;

/**
 * 클럽 게시판 Action 공통 보조 클래스
 *
 * 목적:
 * - 로그인 사용자 번호 조회
 * - 클럽 번호 해석
 * - 클럽 소속 여부 검증
 * - 공지 작성 권한 검증
 * - 게시글/댓글 입력값 검증
 * - 공통 alert view 반환
 *
 * 삭제 정책:
 * - 팀 게시판은 soft delete가 아니라 물리 삭제
 * - 따라서 status 관련 로직 없음
 */
public final class ClubBoardActionSupport {

    public static final int PAGE_SIZE = 20;

    public static final String VIEW_ALERT = "common/alert.jsp";

    private ClubBoardActionSupport() {}

    /**
     * 로그인 사용자 번호 조회.
     *
     * AuthUtil 내부에서 session.user_num이
     * Integer, Long, String인 경우를 모두 처리한다.
     */
    public static int getLoginUserNum(HttpServletRequest request) {
        return AuthUtil.getLoginUserNum(request);
    }

    /**
     * 비로그인 접근 차단.
     *
     * 반환:
     * - 로그인 상태: null
     * - 비로그인 상태: common/alert.jsp
     */
    public static String requireLogin(HttpServletRequest request) {
        int userNum = getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        return null;
    }

    /**
     * 요청에서 클럽 번호를 결정한다.
     *
     * 우선순위:
     * 1. request parameter club_num
     * 2. 로그인 사용자의 현재 소속 클럽
     *
     * 반환:
     * - 클럽 있음: club_num
     * - 클럽 없음: 0
     */
    public static int resolveClubNum(
            HttpServletRequest request,
            ClubBoardDAO dao,
            int userNum) throws Exception {

        int clubNum = parseInt(request.getParameter("club_num"), 0);

        if (clubNum <= 0) {
            clubNum = dao.getMyActiveClubNum(userNum);
        }

        return clubNum;
    }

    /**
     * 클럽 게시판 접근 권한 검증.
     *
     * 조건:
     * - 클럽 번호가 있어야 함
     * - 로그인 사용자가 해당 클럽의 활성 팀원이어야 함
     *
     * 반환:
     * - 접근 가능: null
     * - 접근 불가: common/alert.jsp
     */
    public static String requireClubMember(
            HttpServletRequest request,
            ClubBoardDAO dao,
            int clubNum,
            int userNum) throws Exception {

        if (clubNum <= 0) {
            return alert(
                    request,
                    "소속된 클럽이 없습니다. 클럽 가입 후 이용할 수 있습니다.",
                    request.getContextPath() + "/user/team/list.do");
        }

        if (!dao.isActiveMember(clubNum, userNum)) {
            return alert(
                    request,
                    "팀 소속원만 클럽 게시판을 이용할 수 있습니다.",
                    request.getContextPath() + "/user/team/detail.do?club_num=" + clubNum);
        }

        return null;
    }

    /**
     * 공지사항 작성 권한 검증.
     *
     * 조건:
     * - category가 공지사항이 아닐 경우 통과
     * - category가 공지사항이면 팀장만 통과
     *
     * 반환:
     * - 가능: null
     * - 불가: common/alert.jsp
     */
    public static String requireNoticeWritePermission(
            HttpServletRequest request,
            ClubBoardDAO dao,
            int clubNum,
            int userNum,
            int category) throws Exception {

        if (category != ClubBoardVO.CATEGORY_NOTICE) {
            return null;
        }

        int role = dao.getMemberRole(clubNum, userNum);

        if (role != ClubBoardDAO.ROLE_LEADER) {
            return alert(
                    request,
                    "공지사항은 팀장만 작성할 수 있습니다.",
                    request.getContextPath()
                            + "/user/team/board/list.do?club_num="
                            + clubNum);
        }

        return null;
    }

    /**
     * 게시글 상세/수정/삭제 접근 시 게시글 유효성 검증.
     *
     * 조건:
     * - 게시글이 존재해야 함
     * - 게시글이 해당 클럽 소속 게시글이어야 함
     * - 로그인 사용자가 해당 클럽 소속 팀원이어야 함
     */
    public static String requireBoardAccessible(
            HttpServletRequest request,
            ClubBoardDAO dao,
            ClubBoardVO board,
            int clubNum,
            int userNum) throws Exception {

        if (board == null) {
            return alert(
                    request,
                    "존재하지 않는 게시글입니다.",
                    request.getContextPath()
                            + "/user/team/board/list.do?club_num="
                            + clubNum);
        }

        if (board.getClubNum() != clubNum) {
            return alert(
                    request,
                    "해당 클럽의 게시글이 아닙니다.",
                    request.getContextPath()
                            + "/user/team/board/list.do?club_num="
                            + clubNum);
        }

        return requireClubMember(request, dao, board.getClubNum(), userNum);
    }

    /**
     * 게시글 작성자 본인 검증.
     *
     * 팀장도 타인의 글은 수정/삭제 불가.
     */
    public static String requireBoardWriter(
            HttpServletRequest request,
            ClubBoardVO board,
            int userNum) {

        if (board == null) {
            return alert(
                    request,
                    "존재하지 않는 게시글입니다.",
                    request.getContextPath() + "/user/team/board/list.do");
        }

        if (board.getUserNum() != userNum) {
            return alert(
                    request,
                    "본인이 작성한 게시글만 수정 또는 삭제할 수 있습니다.",
                    request.getContextPath()
                            + "/user/team/board/detail.do?board_num="
                            + board.getBoardNum()
                            + "&club_num="
                            + board.getClubNum());
        }

        return null;
    }

    /**
     * 게시글 입력값 검증.
     *
     * 제목:
     * - 필수
     * - 최대 100자
     *
     * 본문:
     * - 필수
     * - 현재 DB VARCHAR2(4000) 기준 최대 4000자
     */
    public static String validatePost(String title, String content) {
        String cleanTitle = trim(title);
        String cleanContent = trim(content);

        if (cleanTitle.length() == 0) {
            return "제목을 입력하세요.";
        }

        if (cleanTitle.length() > 100) {
            return "제목은 최대 100자까지 입력할 수 있습니다.";
        }

        if (cleanContent.length() == 0) {
            return "본문을 입력하세요.";
        }

        if (cleanContent.length() > 4000) {
            return "본문은 현재 DB 기준 최대 4000자까지 입력할 수 있습니다.";
        }

        return null;
    }

    /**
     * 댓글 입력값 검증.
     *
     * 댓글:
     * - 필수
     * - 최대 500자
     */
    public static String validateComment(String content) {
        String cleanContent = trim(content);

        if (cleanContent.length() == 0) {
            return "댓글 내용을 입력하세요.";
        }

        if (cleanContent.length() > 500) {
            return "댓글은 최대 500자까지 입력할 수 있습니다.";
        }

        return null;
    }

    /**
     * 카테고리 파싱.
     *
     * 허용:
     * - 0 = 전체
     * - 1 = 자유
     * - 2 = 공지사항
     * - 3 = 전술토론
     */
    public static int parseCategory(String value, int defaultValue) {
        int category = parseInt(value, defaultValue);

        if (category == 0
                || category == ClubBoardVO.CATEGORY_FREE
                || category == ClubBoardVO.CATEGORY_NOTICE
                || category == ClubBoardVO.CATEGORY_TACTIC) {
            return category;
        }

        return defaultValue;
    }

    /**
     * 작성/수정용 카테고리 파싱.
     *
     * 작성 시 전체(0)는 허용하지 않는다.
     */
    public static int parseWriteCategory(String value) {
        int category = parseInt(value, ClubBoardVO.CATEGORY_FREE);

        if (category == ClubBoardVO.CATEGORY_FREE
                || category == ClubBoardVO.CATEGORY_NOTICE
                || category == ClubBoardVO.CATEGORY_TACTIC) {
            return category;
        }

        return ClubBoardVO.CATEGORY_FREE;
    }

    /**
     * 페이지 번호 파싱.
     */
    public static int parsePageNum(String value) {
        int pageNum = parseInt(value, 1);

        if (pageNum < 1) {
            return 1;
        }

        return pageNum;
    }

    /**
     * Oracle ROWNUM 페이징 시작 행.
     *
     * pageNum = 1, pageSize = 20이면 startRow = 1
     */
    public static int getStartRow(int pageNum, int pageSize) {
        return (pageNum - 1) * pageSize + 1;
    }

    /**
     * Oracle ROWNUM 페이징 끝 행.
     *
     * pageNum = 1, pageSize = 20이면 endRow = 20
     */
    public static int getEndRow(int pageNum, int pageSize) {
        return pageNum * pageSize;
    }

    /**
     * 문자열 → int 변환.
     */
    public static int parseInt(String value, int defaultValue) {
        try {
            if (value == null) {
                return defaultValue;
            }

            String cleanValue = value.trim();

            if (cleanValue.length() == 0 || "all".equals(cleanValue)) {
                return defaultValue;
            }

            return Integer.parseInt(cleanValue);

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    /**
     * null-safe trim.
     */
    public static String trim(String value) {
        return value == null ? "" : value.trim();
    }

    /**
     * 공통 alert view 반환.
     *
     * common/alert.jsp는 request attribute로
     * alertMsg, redirectUrl을 받는다.
     */
    public static String alert(
            HttpServletRequest request,
            String message,
            String redirectUrl) {

        request.setAttribute("alertMsg", message);
        request.setAttribute("redirectUrl", redirectUrl);

        return VIEW_ALERT;
    }

    /**
     * 게시글 목록 URL 생성.
     */
    public static String boardListUrl(
            HttpServletRequest request,
            int clubNum) {

        return request.getContextPath()
                + "/user/team/board/list.do?club_num="
                + clubNum;
    }

    /**
     * 게시글 목록 URL 생성.
     * 카테고리까지 유지할 때 사용한다.
     */
    public static String boardListUrl(
            HttpServletRequest request,
            int clubNum,
            int category) {

        return request.getContextPath()
                + "/user/team/board/list.do?club_num="
                + clubNum
                + "&category="
                + category;
    }

    /**
     * 게시글 상세 URL 생성.
     */
    public static String boardDetailUrl(
            HttpServletRequest request,
            int clubNum,
            int boardNum) {

        return request.getContextPath()
                + "/user/team/board/detail.do?club_num="
                + clubNum
                + "&board_num="
                + boardNum;
    }
}