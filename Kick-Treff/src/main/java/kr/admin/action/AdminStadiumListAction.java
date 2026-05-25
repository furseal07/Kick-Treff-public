package kr.admin.action;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.admin.dao.AdminStadiumDAO;
import kr.admin.vo.AdminStadiumVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;
import kr.util.AuthUtil;
import kr.util.PagingUtil;

public class AdminStadiumListAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
        String authView = checkAdmin(request);
        if (authView != null) return authView;

        String status = nvl(request.getParameter("status"));
        String sportType = nvl(request.getParameter("sportType"));
        String keyword = nvl(request.getParameter("keyword"));
        String sort = nvl(request.getParameter("sort"));
        String pageNum = nvl(request.getParameter("pageNum"));

        if (pageNum.length() == 0) pageNum = "1";
        if (sort.length() == 0) sort = "latest";

        int currentPage = parseInt(pageNum, 1);

        AdminStadiumDAO dao = AdminStadiumDAO.getInstance();
        int count = dao.getStadiumCount(status, sportType, keyword);

        String addKey = ""
                + appendParam("status", status)
                + appendParam("sportType", sportType)
                + appendParam("keyword", keyword)
                + appendParam("sort", sort);

        String ctxPath = request.getContextPath();
        PagingUtil page = new PagingUtil(
            currentPage, count, 20, 10,
            ctxPath + "/adm/stadium/list.do",  // ← 컨텍스트 패스 포함
            addKey
        );

        List<AdminStadiumVO> stadiumList = null;
        if (count > 0) {
            stadiumList = dao.getStadiumList(
                    page.getStartRow(),
                    page.getEndRow(),
                    status,
                    sportType,
                    keyword,
                    sort
            );
        }

        request.setAttribute("count", count);
        request.setAttribute("stadiumList", stadiumList);
        request.setAttribute("pagingHtml", page.getPage());

        request.setAttribute("availableCount", dao.getStatusCount(1));
        request.setAttribute("suspendedCount", dao.getStatusCount(2));
        request.setAttribute("deletedCount", dao.getStatusCount(3));
        request.setAttribute("footballCount", dao.getSportTypeCount(1));
        request.setAttribute("futsalCount", dao.getSportTypeCount(2));

        request.setAttribute("status", status);
        request.setAttribute("sportType", sportType);
        request.setAttribute("keyword", keyword);
        request.setAttribute("sort", sort);

        return "adm/stadiumList.jsp";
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