package kr.match.action;

import java.sql.Date;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import kr.controller.Action;
import kr.match.vo.Stadium_ReservationVO;
import kr.stadiums.dao.StadiumsDAO;
import kr.util.StringUtil;

public class SlotsAction implements Action {
	@Override
	public String execute(HttpServletRequest request, HttpServletResponse response) throws Exception {
		long stadium_num = Long.parseLong(request.getParameter("stadium_num"));
		String res_date = request.getParameter("res_date");
		Map<String,Object> mapAjax = new HashMap<String,Object>();
		StadiumsDAO stadium = StadiumsDAO.getInstance();
		List<Stadium_ReservationVO> list = stadium.getStadiumReservationList(stadium_num, res_date);
		
		List<String> res_time = new ArrayList<String>();
		for(Stadium_ReservationVO vo : list) {
			if(vo.getStatus() != 2) {
				res_time.add(vo.getRes_time());
			}
		}
		
		
		mapAjax.put("res_time", res_time);
		
		return StringUtil.parseJSON(request, mapAjax);
	}

}
