package kr.community.action;

import java.net.URLEncoder;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityVO;
import kr.controller.Action;
import kr.util.PagingUtil;

public class CommunityListAction implements Action {

    private static final int ROW_COUNT = 10;
    private static final int PAGE_COUNT = 10;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        /*
         * 뒤로가기 시 브라우저가 이전 목록 HTML을 그대로 보여주는 문제 방지
         */
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        int currentPage = parsePage(request.getParameter("pageNum"));

        String keyfield = normalize(request.getParameter("keyfield"), "title");
        String keyword = normalize(request.getParameter("keyword"), "");
        String category = normalize(request.getParameter("category"), "all");
        String sort = normalize(request.getParameter("sort"), "latest");

        if (!"title".equals(keyfield) && !"writer".equals(keyfield) && !"all".equals(keyfield)) {
            keyfield = "title";
        }

        if (!"views".equals(sort) && !"comment".equals(sort)) {
            sort = "latest";
        }

        CommunityDAO dao = CommunityDAO.getInstance();

        int count = dao.getBoardCount(keyfield, keyword, category);

        String pageUrl = request.getContextPath() + "/com/community/list.do";

        PagingUtil page = new PagingUtil(
                currentPage,
                count,
                ROW_COUNT,
                PAGE_COUNT,
                pageUrl,
                buildAddKey(category, sort, keyfield, keyword)
        );

        List<CommunityVO> list = null;

        if (count > 0) {
            list = dao.getBoardList(
                    page.getStartRow(),
                    page.getEndRow(),
                    keyfield,
                    keyword,
                    category,
                    sort
            );
        }

        request.setAttribute("postList", list);
        request.setAttribute("totalCount", count);
        request.setAttribute("pagingHtml", page.getPage());

        request.setAttribute("currentCategory", category);
        request.setAttribute("currentSort", sort);
        request.setAttribute("currentKeyfield", keyfield);
        request.setAttribute("currentKeyword", keyword);

        /*
         * 오른쪽 패널 데이터
         * 이전 단계에서 getHotBoardList / getRecruitBoardList를 추가했다면 그대로 사용
         */
        List<CommunityVO> hotPostList = dao.getHotBoardList(5);
        List<CommunityVO> recruitPostList = dao.getRecruitBoardList(3);

        request.setAttribute("hotPostList", hotPostList);
        request.setAttribute("recruitPostList", recruitPostList);

        return "community/list.jsp";
    }

    private int parsePage(String pageNum) {
        try {
            int page = Integer.parseInt(pageNum);

            if (page < 1) {
                return 1;
            }

            return page;
        } catch (Exception e) {
            return 1;
        }
    }

    private String normalize(String value, String defaultValue) {
        if (value == null) {
            return defaultValue;
        }

        value = value.trim();

        if (value.length() == 0) {
            return defaultValue;
        }

        return value;
    }

    private String buildAddKey(String category, String sort, String keyfield, String keyword) throws Exception {
        StringBuilder sb = new StringBuilder();

        sb.append("&category=").append(enc(category));
        sb.append("&sort=").append(enc(sort));
        sb.append("&keyfield=").append(enc(keyfield));

        if (keyword != null && keyword.trim().length() > 0) {
            sb.append("&keyword=").append(enc(keyword.trim()));
        }

        return sb.toString();
    }

    private String enc(String value) throws Exception {
        return URLEncoder.encode(value == null ? "" : value, "UTF-8");
    }
}