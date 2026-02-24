package scrms.servlets;

import com.google.gson.Gson;
import scrms.dao.DAOFactory;
import scrms.dao.EquipmentDAO;
import scrms.model.Equipment;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "EquipmentListServlet", urlPatterns = {"/api/equipment/list"})
public class EquipmentListServlet extends HttpServlet {
    private final EquipmentDAO equipmentDAO = DAOFactory.getEquipmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        List<Equipment> list = equipmentDAO.findAll();
        resp.setContentType("application/json");
        resp.getWriter().write(new Gson().toJson(list));
    }
}
