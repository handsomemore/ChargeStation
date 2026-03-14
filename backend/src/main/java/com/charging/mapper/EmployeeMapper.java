package com.charging.mapper;

import com.charging.entity.Employee;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import org.apache.ibatis.annotations.Update;

import java.util.List;

/**
 * 维修人员 Mapper
 */
@Mapper
public interface EmployeeMapper {

    @Select("SELECT * FROM employee WHERE status = 'IDLE'")
    List<Employee> selectAllIdle();

    @Select("SELECT * FROM employee")
    List<Employee> selectAll();

    @Select("SELECT * FROM employee WHERE id = #{id}")
    Employee selectById(Long id);

    @Select("SELECT COUNT(*) FROM employee WHERE status = #{status}")
    long countByStatus(@Param("status") String status);

    @Update("UPDATE employee SET longitude=#{longitude}, latitude=#{latitude} WHERE id=#{id}")
    int updateLocation(Employee employee);
}
