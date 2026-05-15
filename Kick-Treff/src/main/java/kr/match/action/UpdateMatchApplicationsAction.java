package kr.match.action;

import java.util.HashMap;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;
import kr.match.dao.MatchDAO;
import kr.util.StringUtil;

public class UpdateMatchApplicationsAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        Map<String, Object> mapAjax = new HashMap<>();

        HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");

        if (user_num == null) {
            mapAjax.put("result", "logout");
            mapAjax.put("message", "로그인이 필요합니다.");
            return StringUtil.parseJSON(request, mapAjax);
        }

        try {
            long apply_num = Long.parseLong(request.getParameter("apply_num"));
            int status = Integer.parseInt(request.getParameter("status"));

            if (status != 2 && status != 3) {
                mapAjax.put("result", "wrongStatus");
                mapAjax.put("message", "잘못된 요청입니다.");
                return StringUtil.parseJSON(request, mapAjax);
            }

            MatchDAO dao = MatchDAO.getInstance();
            dao.updateMatchApplication(apply_num, status);

            mapAjax.put("result", "success");
            mapAjax.put("status", status);

        } catch (Exception e) {
            e.printStackTrace();

            mapAjax.put("result", "error");
            mapAjax.put("message", e.getMessage());
        }

        return StringUtil.parseJSON(request, mapAjax);
    }
}