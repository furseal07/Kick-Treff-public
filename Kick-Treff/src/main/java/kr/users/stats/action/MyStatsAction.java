package kr.users.stats.action;

import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.users.stats.dao.MyStatsDAO;
import kr.users.stats.vo.MyMatchHistoryVO;
import kr.users.stats.vo.MyStatsVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

/**
 * 사용자 마이페이지 - 개인 상세 스탯 화면
 * URL: /user/mypage/stats.do
 */
public class MyStatsAction implements Action {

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

        MyStatsDAO dao = MyStatsDAO.getInstance();
        MyStatsVO myStats = dao.getMyStats(userNum);

        if (myStats == null) {
            request.setAttribute("alertMsg", "회원 정보를 찾을 수 없습니다. 다시 로그인해주세요.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/users/loginUserForm.do");
            return "common/alert.jsp";
        }

        if (myStats.getRole() == 3) {
            request.setAttribute("alertMsg", "심판 계정은 개인 스탯 메뉴를 이용할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/ref/dashboard.do");
            return "common/alert.jsp";
        }

        if (myStats.getRole() == 9) {
            request.setAttribute("alertMsg", "관리자 계정은 사용자 개인 스탯 메뉴를 이용할 수 없습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/adm/dashboard.do");
            return "common/alert.jsp";
        }

        int currentPage = parseInt(request.getParameter("pageNum"), 1);
        int historyCount = dao.getHistoryCount(userNum);

        PagingUtil page = new PagingUtil(
                currentPage,
                historyCount,
                ROW_COUNT,
                PAGE_COUNT,
                request.getContextPath() + "/user/mypage/stats.do"
        );

        List<MyMatchHistoryVO> historyList = null;
        if (historyCount > 0) {
            historyList = dao.getHistoryList(userNum, page.getStartRow(), page.getEndRow());
        }

        request.setAttribute("myStats", myStats);
        request.setAttribute("historyList", historyList);
        request.setAttribute("historyCount", historyCount);
        request.setAttribute("pagingHtml", historyCount > 0 ? page.getPage() : "");
        request.setAttribute("currentPage", currentPage);

        return "users/myStats.jsp";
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