package kr.teamboard.action;

import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.teamboard.dao.ClubBoardDAO;
import kr.teamboard.vo.ClubBoardVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

/**
 * 클럽 게시판 목록 Action
 *
 * URL:
 * - /user/team/board/list.do
 *
 * 접근 권한:
 * - 로그인 필수
 * - 해당 클럽 소속 회원만 접근 가능
 *
 * 기능:
 * - 카테고리별 조회
 * - 검색
 * - 20건 페이징
 * - 공지사항 상단 고정
 *
 * 삭제 정책:
 * - 팀 게시판은 물리 삭제
 * - post.status 조건 사용 안 함
 */
public class ClubBoardListAction implements Action {

    @Override
    public String execute(
            HttpServletRequest request,
            HttpServletResponse response) throws Exception {

    	/*
         * 뒤로가기 시 목록이 브라우저 캐시로 복원되면
         * 상세 조회 후 증가한 조회수가 바로 보이지 않을 수 있으므로
         * 클럽 게시판 목록은 항상 최신 데이터로 다시 조회하게 한다.
         */
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
    	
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
        // club_num 파라미터가 있으면 그 클럽,
        // 없으면 로그인 사용자의 현재 소속 클럽으로 처리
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

        // 4. 카테고리
        // 0 = 전체
        // 1 = 자유
        // 2 = 공지사항
        // 3 = 전술토론
        //
        // 요구사항 기본값은 공지사항이므로 2로 둔다.
        int category = ClubBoardActionSupport.parseCategory(
                request.getParameter("category"),
                ClubBoardVO.CATEGORY_NOTICE);

        // 5. 검색 조건
        // keyfield:
        // - title
        // - content
        // - writer
        // - all
        String keyfield = ClubBoardActionSupport.trim(
                request.getParameter("keyfield"));

        String keyword = ClubBoardActionSupport.trim(
                request.getParameter("keyword"));

        if (keyfield.length() == 0) {
            keyfield = "title";
        }

        if (!"title".equals(keyfield)
                && !"content".equals(keyfield)
                && !"writer".equals(keyfield)
                && !"all".equals(keyfield)) {
            keyfield = "title";
        }

        // 6. 페이지 번호
        int pageNum = ClubBoardActionSupport.parsePageNum(
                request.getParameter("pageNum"));

        // 7. 전체 게시글 수
        int count = dao.getBoardCount(
                clubNum,
                category,
                keyfield,
                keyword);

        // 8. 페이징
        PagingUtil page = new PagingUtil(
                keyfield,
                keyword,
                pageNum,
                count,
                ClubBoardActionSupport.PAGE_SIZE,
                10,
                request.getContextPath() + "/user/team/board/list.do",
                "&club_num=" + clubNum + "&category=" + category);

        // 9. 목록 조회
        List<ClubBoardVO> boardList = null;

        if (count > 0) {
            boardList = dao.getBoardList(
                    clubNum,
                    category,
                    keyfield,
                    keyword,
                    page.getStartRow(),
                    page.getEndRow());
        }

        // 10. 카테고리별 게시글 수
        Map<Integer, Integer> categoryCounts = dao.getCategoryCounts(clubNum);

        // 11. 클럽 정보 및 로그인 사용자의 클럽 역할
        String clubName = dao.getClubName(clubNum);
        int memberRole = dao.getMemberRole(clubNum, userNum);
        boolean leader = memberRole == ClubBoardDAO.ROLE_LEADER;

        // 12. 사이드바/다른 JSP에서 재사용할 수 있게 세션에도 저장
        request.getSession().setAttribute("myClubNum", Integer.valueOf(clubNum));
        request.getSession().setAttribute("clubRole", Integer.valueOf(memberRole));
        request.getSession().setAttribute("isClubLeader", Boolean.valueOf(leader));

        // 13. JSP 전달값
        request.setAttribute("clubNum", Integer.valueOf(clubNum));
        request.setAttribute("clubName", clubName);

        request.setAttribute("memberRole", Integer.valueOf(memberRole));
        request.setAttribute("isLeader", Boolean.valueOf(leader));

        request.setAttribute("currentCategory", Integer.valueOf(category));
        request.setAttribute("keyfield", keyfield);
        request.setAttribute("keyword", keyword);

        request.setAttribute("totalCount", Integer.valueOf(count));
        request.setAttribute("boardList", boardList);

        request.setAttribute("categoryCounts", categoryCounts);
        request.setAttribute("countAll", getCount(categoryCounts, 0));
        request.setAttribute("countFree", getCount(categoryCounts, ClubBoardVO.CATEGORY_FREE));
        request.setAttribute("countNotice", getCount(categoryCounts, ClubBoardVO.CATEGORY_NOTICE));
        request.setAttribute("countTactic", getCount(categoryCounts, ClubBoardVO.CATEGORY_TACTIC));

        // PagingUtil은 count가 0이면 내부 page가 null이라 getPage() 호출하면 NPE 위험이 있음.
        request.setAttribute("pagingHtml", count > 0 ? page.getPage() : "");

        return "user/team/board/list.jsp";
    }

    private Integer getCount(Map<Integer, Integer> map, int key) {
        if (map == null) {
            return Integer.valueOf(0);
        }

        Integer value = map.get(Integer.valueOf(key));

        if (value == null) {
            return Integer.valueOf(0);
        }

        return value;
    }
}