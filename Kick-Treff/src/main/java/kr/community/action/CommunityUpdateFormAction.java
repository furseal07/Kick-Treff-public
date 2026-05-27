package kr.community.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.community.dao.CommunityDAO;
import kr.community.vo.CommunityVO;
import kr.controller.Action;
import kr.users.vo.UsersVO;

public class CommunityUpdateFormAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        long userNum = getLoginUserNum(request);

        if (userNum <= 0) {
            return "redirect:/users/loginUserForm.do";
        }

        UsersVO loginUser = (UsersVO) request.getSession().getAttribute("loginUser");

        if (loginUser != null && loginUser.getRole() == 3) {
            return alert(
                    request,
                    "심판 계정은 게시글을 수정할 수 없습니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        long boardNum = parseLong(request.getParameter("board_num"));

        if (boardNum <= 0) {
            boardNum = parseLong(request.getParameter("boardNum"));
        }

        if (boardNum <= 0) {
            return alert(
                    request,
                    "잘못된 게시글 접근입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        CommunityDAO dao = CommunityDAO.getInstance();

        CommunityVO community = dao.getBoardDetail(boardNum);

        if (community == null) {
            return alert(
                    request,
                    "존재하지 않는 게시글입니다.",
                    request.getContextPath() + "/com/community/list.do"
            );
        }

        if (community.getUser_num() != userNum) {
            return alert(
                    request,
                    "게시글 작성자만 수정할 수 있습니다.",
                    request.getContextPath() + "/com/community/detail.do?board_num=" + boardNum
            );
        }

        request.setAttribute("community", community);
        request.setAttribute("post", community);

        return "community/updateForm.jsp";
    }

    private long getLoginUserNum(HttpServletRequest request) {
        Object userNum = request.getSession().getAttribute("user_num");

        if (userNum instanceof Number) {
            return ((Number) userNum).longValue();
        }

        try {
            return Long.parseLong(String.valueOf(userNum));
        } catch (Exception e) {
            return 0;
        }
    }

    private long parseLong(String value) {
        try {
            if (value == null || value.trim().length() == 0) {
                return 0;
            }

            return Long.parseLong(value.trim());
        } catch (Exception e) {
            return 0;
        }
    }

    private String alert(HttpServletRequest request, String message, String url) {
        request.setAttribute("notice_msg", message);
        request.setAttribute("notice_url", url);
        return "common/alert_view.jsp";
    }
}