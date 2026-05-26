package kr.community.action;

import java.net.URLEncoder;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.community.dao.MyCommunityPostDAO;
import kr.community.vo.MyCommunityPostVO;
import kr.controller.Action;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

/**
 * 커뮤니티 - 내가 쓴 게시글 목록
 *
 * URL:
 * /com/community/myPosts.do
 */
public class CommunityMyPostsAction implements Action {

    private static final int ROW_COUNT = 10;
    private static final int PAGE_COUNT = 10;

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        String boardType = normalizeBoardType(request.getParameter("boardType"));
        String keyword = normalizeKeyword(request.getParameter("keyword"));
        int currentPage = parseInt(request.getParameter("pageNum"), 1);

        MyCommunityPostDAO dao = MyCommunityPostDAO.getInstance();

        int count = dao.getMyPostCount(userNum, boardType, keyword);

        String pageUrl = request.getContextPath() + "/com/community/myPosts.do";
        String addKey = "&boardType=" + boardType;

        if (keyword.length() > 0) {
            addKey += "&keyword=" + URLEncoder.encode(keyword, "UTF-8");
        }

        PagingUtil page = new PagingUtil(
                currentPage,
                count,
                ROW_COUNT,
                PAGE_COUNT,
                pageUrl,
                addKey
        );

        List<MyCommunityPostVO> myPostList = null;

        if (count > 0) {
            myPostList = dao.getMyPostList(
                    userNum,
                    boardType,
                    keyword,
                    page.getStartRow(),
                    page.getEndRow()
            );
        }

        request.setAttribute("myPostList", myPostList);
        request.setAttribute("myPostCount", count);
        request.setAttribute("boardType", boardType);
        request.setAttribute("keyword", keyword);
        request.setAttribute("pagingHtml", count > 0 ? page.getPage() : "");

        return "community/myPosts.jsp";
    }

    private String normalizeBoardType(String boardType) {
        if ("community".equals(boardType)) {
            return "community";
        }

        if ("team".equals(boardType)) {
            return "team";
        }

        return "all";
    }

    private String normalizeKeyword(String keyword) {
        if (keyword == null) {
            return "";
        }

        return keyword.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            int parsed = Integer.parseInt(value);
            return parsed > 0 ? parsed : defaultValue;

        } catch (Exception e) {
            return defaultValue;
        }
    }
}