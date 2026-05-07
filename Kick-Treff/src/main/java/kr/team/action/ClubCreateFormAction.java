package kr.team.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.util.StringUtil;

public class ClubCreateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        String mode = request.getParameter("mode");

        if ("checkName".equals(mode)) {
            return checkClubName(request);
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