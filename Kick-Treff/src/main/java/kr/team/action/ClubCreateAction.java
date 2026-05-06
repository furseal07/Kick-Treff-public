package kr.team.action;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import kr.controller.Action;
import kr.team.dao.ClubDAO;
import kr.team.vo.ClubVO;

public class ClubCreateAction implements Action {

    @Override
    public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {

        request.setCharacterEncoding("UTF-8");

        int userNum = getLoginUserNum(request);

        /*
         * 로그인 기능 붙기 전 로컬 테스트가 필요하면 임시로 사용.
         * main에 올릴 때는 반드시 제거.
         */
        userNum = 1301;

        if (userNum <= 0) {
            request.setAttribute("errorMsg", "로그인 후 클럽을 생성할 수 있습니다.");
            return "user/team/createForm.jsp";
        }

        String name = trim(request.getParameter("name"));
        String region = trim(request.getParameter("region"));
        String descri = trim(request.getParameter("descri"));
        String maxNumberParam = trim(request.getParameter("max_number"));
        String photo = trim(request.getParameter("photo"));

        int maxNumber = parseInt(maxNumberParam, 20);

        if (photo.length() == 0) {
            photo = null;
        }

        ClubVO club = new ClubVO();
        club.setUserNum(userNum);
        club.setName(name);
        club.setRegion(region);
        club.setDescri(descri);
        club.setMaxNumber(maxNumber);
        club.setPhoto(photo);

        // clubs.status: 1=모집중, 2=모집마감, 3=해체
        club.setStatus(1);

        request.setAttribute("club", club);

        String errorMsg = validateClub(club);

        if (errorMsg != null) {
            request.setAttribute("errorMsg", errorMsg);
            return "user/team/createForm.jsp";
        }

        ClubDAO dao = ClubDAO.getInstance();

        try {
            int clubNum = dao.insertClub(club);

            /*
             * 팀 상세 페이지가 아직 없으면 createForm으로 임시 이동.
             */
            return "redirect:/user/team/createForm.do?created=1&clubNum=" + clubNum;

            /*
             * 팀 상세 페이지 구현 후에는 이걸 권장.
             * return "redirect:/com/team/detail.do?clubNum=" + clubNum;
             */

        } catch (IllegalStateException e) {
            if ("ALREADY_HAS_CLUB".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "이미 소속된 팀이 있습니다. 기존 팀에서 탈퇴 후 생성 가능합니다.");
            } else if ("DUPLICATED_CLUB_NAME".equals(e.getMessage())) {
                request.setAttribute("errorMsg", "이미 사용 중인 클럽명입니다.");
            } else {
                request.setAttribute("errorMsg", "클럽 생성 중 오류가 발생했습니다.");
            }

            return "user/team/createForm.jsp";
        }
    }

    private int getLoginUserNum(HttpServletRequest request) {
        HttpSession session = request.getSession(false);

        if (session == null) {
            return 0;
        }

        /*
         * 로그인 담당자 세션명에 맞춰 둘 중 하나를 사용.
         */
        Object value = session.getAttribute("user_num");

        if (value == null) {
            value = session.getAttribute("userNum");
        }

        if (value instanceof Integer) {
            return ((Integer)value).intValue();
        }

        if (value instanceof String) {
            try {
                return Integer.parseInt((String)value);
            } catch (NumberFormatException e) {
                return 0;
            }
        }

        return 0;
    }

    private String validateClub(ClubVO club) {
        if (isBlank(club.getName())) {
            return "클럽명을 입력하세요.";
        }

        if (club.getName().length() < 2 || club.getName().length() > 50) {
            return "클럽명은 2자 이상 50자 이하로 입력하세요.";
        }

        if (!club.getName().matches("^[가-힣a-zA-Z0-9 _-]+$")) {
            return "클럽명은 한글, 영문, 숫자, 공백, -, _ 만 사용할 수 있습니다.";
        }

        if (isBlank(club.getRegion())) {
            return "활동 지역을 선택하세요.";
        }

        if (isBlank(club.getDescri())) {
            return "클럽 소개를 입력하세요.";
        }

        if (club.getDescri().length() > 4000) {
            return "클럽 소개는 최대 4000자까지 입력할 수 있습니다.";
        }

        if (club.getMaxNumber() < 2 || club.getMaxNumber() > 99) {
            return "인원 제한은 2명 이상 99명 이하로 선택하세요.";
        }

        if (club.getPhoto() != null && club.getPhoto().length() > 400) {
            return "로고 이미지 URL은 최대 400자까지 입력할 수 있습니다.";
        }

        return null;
    }

    private String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private int parseInt(String value, int defaultValue) {
        try {
            if (value == null || value.trim().length() == 0) {
                return defaultValue;
            }

            return Integer.parseInt(value.trim());

        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().length() == 0;
    }
}