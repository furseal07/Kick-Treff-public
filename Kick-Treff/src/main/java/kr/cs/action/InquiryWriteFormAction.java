package kr.cs.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import kr.controller.Action;

public class InquiryWriteFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        HttpSession session = request.getSession();
        Long user_num = (Long) session.getAttribute("user_num");

        if (user_num == null) {
            response.setContentType("text/html; charset=UTF-8");
            response.getWriter().println("<script>");
            response.getWriter().println("alert('로그인 후 이용 가능합니다.');");
            response.getWriter().println("location.href='" + request.getContextPath() + "/users/loginUserForm.do';");
            response.getWriter().println("</script>");
            return null;
        }

        return "inquiry/inquiryWriteForm.jsp";
    }
}