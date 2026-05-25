package kr.admin.action;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminUserDAO;
import kr.admin.vo.AdminUserVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

public class AdminUserListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        String status = nvl(request.getParameter("status"));
        String roleFilter = nvl(request.getParameter("roleFilter"));
        String searchType = nvl(request.getParameter("searchType"));
        String keyword = nvl(request.getParameter("keyword"));
        String sort = nvl(request.getParameter("sort"));
        String pageNum = nvl(request.getParameter("pageNum"));

        if (pageNum.length() == 0) pageNum = "1";
        if (sort.length() == 0) sort = "latest";
        if (searchType.length() == 0) searchType = "all";

        int currentPage = parseInt(pageNum, 1);

        AdminUserDAO dao = AdminUserDAO.getInstance();

        int count = dao.getUserCount(status, roleFilter, searchType, keyword);

        String addKey = ""
                + appendParam("status", status)
                + appendParam("roleFilter", roleFilter)
                + appendParam("searchType", searchType)
                + appendParam("keyword", keyword)
                + appendParam("sort", sort);

        String ctxPath = request.getContextPath();
        PagingUtil page = new PagingUtil(
            currentPage, count, 20, 10,
            ctxPath + "/adm/user/list.do",  // ← 컨텍스트 패스 포함
            addKey
        );

        List<AdminUserVO> userList = null;

        if (count > 0) {
            userList = dao.getUserList(
                    page.getStartRow(),
                    page.getEndRow(),
                    status,
                    roleFilter,
                    sort,
                    searchType,
                    keyword
            );
        }

        request.setAttribute("count", count);
        request.setAttribute("userList", userList);
        request.setAttribute("pagingHtml", page.getPage());

        request.setAttribute("activeCount", dao.getStatusCount(1));
        request.setAttribute("suspendedCount", dao.getStatusCount(2));
        request.setAttribute("deletedCount", dao.getStatusCount(3));
        request.setAttribute("usrCount", dao.getRoleCount("USR"));
        request.setAttribute("ldrCount", dao.getRoleCount("LDR"));
        request.setAttribute("refCount", dao.getRoleCount("REF"));
        request.setAttribute("admCount", dao.getRoleCount("ADM"));

        request.setAttribute("status", status);
        request.setAttribute("roleFilter", roleFilter);
        request.setAttribute("searchType", searchType);
        request.setAttribute("keyword", keyword);
        request.setAttribute("sort", sort);

        return "adm/userList.jsp";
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