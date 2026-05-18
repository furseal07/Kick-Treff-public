package kr.cs.action;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.cs.dao.ReportDAO;
import kr.cs.vo.ReportVO;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

public class AdminReportListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        String status = nvl(request.getParameter("status"));
        String reportType = nvl(request.getParameter("reportType"));
        String sort = nvl(request.getParameter("sort"));
        String searchType = nvl(request.getParameter("searchType"));
        String keyword = nvl(request.getParameter("keyword"));
        String pageNum = nvl(request.getParameter("pageNum"));

        if (pageNum.length() == 0) pageNum = "1";
        if (sort.length() == 0) sort = "latest";
        if (searchType.length() == 0) searchType = "all";

        int currentPage = parseInt(pageNum, 1);

        ReportDAO dao = ReportDAO.getInstance();
        int count = dao.getReportCount(status, reportType, searchType, keyword);

        String addKey = ""
                + appendParam("status", status)
                + appendParam("reportType", reportType)
                + appendParam("sort", sort)
                + appendParam("searchType", searchType)
                + appendParam("keyword", keyword);

        PagingUtil page = new PagingUtil(
                currentPage,
                count,
                10,
                10,
                "/adm/report/list.do",
                addKey
        );

        List<ReportVO> list = null;

        if (count > 0) {
            list = dao.getReportList(
                    page.getStartRow(),
                    page.getEndRow(),
                    status,
                    reportType,
                    sort,
                    searchType,
                    keyword
            );
        }

        request.setAttribute("count", count);
        request.setAttribute("list", list);
        request.setAttribute("pagingHtml", page.getPage());

        request.setAttribute("pendingCount", dao.getStatusCount(1));
        request.setAttribute("completedCount", dao.getStatusCount(2));
        request.setAttribute("rejectedCount", dao.getStatusCount(3));

        request.setAttribute("status", status);
        request.setAttribute("reportType", reportType);
        request.setAttribute("sort", sort);
        request.setAttribute("searchType", searchType);
        request.setAttribute("keyword", keyword);

        return "report/adminReportList.jsp";
    }

    private String checkAdmin(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        UsersVO loginUser = null;

        if (session != null && session.getAttribute("loginUser") instanceof UsersVO) {
            loginUser = (UsersVO) session.getAttribute("loginUser");
        }

        if (loginUser == null) {
            return AuthUtil.loginRequired(request);
        }

        if (loginUser.getRole() != 9) {
            request.setAttribute("alertMsg", "관리자만 접근할 수 있습니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/main/main.do");
            return "common/alert.jsp";
        }

        return null;
    }

    private String nvl(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            return defaultValue;
        }
    }

    private String appendParam(String name, String value) {
        if (value == null || value.length() == 0) {
            return "";
        }

        return "&" + name + "=" + URLEncoder.encode(value, StandardCharsets.UTF_8);
    }
}