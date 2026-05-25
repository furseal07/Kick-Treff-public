package kr.admin.action;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminRefereeAccountDAO;
import kr.admin.vo.AdminRefereeAccountVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

public class AdminRefereeListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        String status = nvl(request.getParameter("status"));
        String keyword = nvl(request.getParameter("keyword"));
        String sort = nvl(request.getParameter("sort"));
        String pageNum = nvl(request.getParameter("pageNum"));

        if (pageNum.length() == 0) pageNum = "1";
        if (sort.length() == 0) sort = "latest";

        int currentPage = parseInt(pageNum, 1);

        AdminRefereeAccountDAO dao = AdminRefereeAccountDAO.getInstance();
        int count = dao.getRefereeCount(status, keyword);

        String addKey = ""
                + appendParam("status", status)
                + appendParam("keyword", keyword)
                + appendParam("sort", sort);

        String ctxPath = request.getContextPath();
        PagingUtil page = new PagingUtil(
            currentPage, count, 20, 10,
            ctxPath + "/adm/referee/list.do",  // ← 컨텍스트 패스 포함
            addKey
        );

        List<AdminRefereeAccountVO> refereeList = null;

        if (count > 0) {
            refereeList = dao.getRefereeList(
                    page.getStartRow(),
                    page.getEndRow(),
                    status,
                    keyword,
                    sort
            );
        }

        request.setAttribute("count", count);
        request.setAttribute("refereeList", refereeList);
        request.setAttribute("pagingHtml", page.getPage());

        request.setAttribute("activeCount", dao.getStatusCount(1));
        request.setAttribute("suspendedCount", dao.getStatusCount(2));
        request.setAttribute("deletedCount", dao.getStatusCount(3));
        request.setAttribute("unassignedCount", dao.getUnassignedRefereeCount());

        request.setAttribute("status", status);
        request.setAttribute("keyword", keyword);
        request.setAttribute("sort", sort);

        return "adm/refereeList.jsp";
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