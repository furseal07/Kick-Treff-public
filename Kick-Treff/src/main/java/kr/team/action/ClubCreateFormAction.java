package kr.team.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.util.AuthUtil;
import kr.util.StringUtil;

public class ClubCreateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        String mode = request.getParameter("mode");

        /*
         * 클럽명 중복확인 AJAX
         */
        if ("checkName".equals(mode)) {
            return checkClubName(request);
        }

        /*
         * 일반 폼 진입은 로그인 필수
         */
        if (!AuthUtil.isLogin(request)) {
            return AuthUtil.loginRequired(request);
        }

        int userNum = AuthUtil.getLoginUserNum(request);

        if (userNum <= 0) {
            return AuthUtil.loginRequired(request);
        }

        /*
         * 이미 소속 클럽이 있으면 클럽 생성 차단
         */
        ClubDAO dao = ClubDAO.getInstance();

        if (dao.getMyActiveClubNum(userNum) > 0) {
            request.setAttribute("alertMsg", "이미 소속된 팀이 있습니다. 기존 팀에서 탈퇴 후 생성 가능합니다.");
            request.setAttribute("redirectUrl", request.getContextPath() + "/user/dashboard.do");
            return "common/alert.jsp";
        }

        return "user/team/createForm.jsp";
    }

    private String checkClubName(HttpServletRequest request) throws Exception {
        String name = request.getParameter("name");
        name = name == null ? "" : name.trim();

        Map<String, String> mapAjax = new HashMap<String, String>();

        if (name.length() == 0) {
            mapAjax.put("result", "invalid");
            mapAjax.put("message", "클럽명을 입력하세요.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        if (name.length() < 2 || name.length() > 50) {
            mapAjax.put("result", "invalid");
            mapAjax.put("message", "클럽명은 2자 이상 50자 이하로 입력하세요.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        if (!name.matches("^[가-힣a-zA-Z0-9 _-]+$")) {
            mapAjax.put("result", "invalid");
            mapAjax.put("message", "클럽명은 한글, 영문, 숫자, 공백, -, _ 만 사용할 수 있습니다.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        ClubDAO dao = ClubDAO.getInstance();
        boolean duplicated = dao.isClubNameDuplicated(name);

        if (duplicated) {
            mapAjax.put("result", "duplicated");
            mapAjax.put("message", "이미 사용 중인 클럽명입니다.");
        } else {
            mapAjax.put("result", "notFound");
            mapAjax.put("message", "사용 가능한 클럽명입니다.");
        }

        return StringUtil.parseJSON(request, mapAjax);
    }
}