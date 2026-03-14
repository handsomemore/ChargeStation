package com.charging.mapper;

import com.charging.entity.MaintenanceTask;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Map;

/**
 * 维修任务 Mapper
 */
@Mapper
public interface MaintenanceTaskMapper {

    @Select("SELECT * FROM maintenance_task ORDER BY create_time DESC")
    List<MaintenanceTask> selectAll();

    @Select("SELECT * FROM maintenance_task WHERE id = #{id}")
    MaintenanceTask selectById(@Param("id") Long id);

    @Select("<script>SELECT * FROM maintenance_task WHERE 1=1 " +
            "<if test='status!=null and status!=\"\"'>AND status=#{status}</if> " +
            "<if test='faultLevel!=null'>AND fault_level=#{faultLevel}</if> " +
            "ORDER BY create_time DESC LIMIT #{offset}, #{size}</script>")
    List<MaintenanceTask> selectByCondition(@Param("status") String status, @Param("faultLevel") Integer faultLevel,
                                            @Param("offset") int offset, @Param("size") int size);

    @Select("<script>SELECT COUNT(*) FROM maintenance_task WHERE 1=1 " +
            "<if test='status!=null and status!=\"\"'>AND status=#{status}</if> " +
            "<if test='faultLevel!=null'>AND fault_level=#{faultLevel}</if></script>")
    long countByCondition(@Param("status") String status, @Param("faultLevel") Integer faultLevel);

    @Insert("INSERT INTO maintenance_task(task_no, station_id, station_name, fault_type, fault_level, fault_desc, " +
            "longitude, latitude, status) " +
            "VALUES(#{taskNo}, #{stationId}, #{stationName}, #{faultType}, #{faultLevel}, #{faultDesc}, " +
            "#{longitude}, #{latitude}, #{status})")
    @Options(useGeneratedKeys = true, keyProperty = "id")
    int insert(MaintenanceTask task);

    @Update("UPDATE maintenance_task SET station_id=#{stationId}, station_name=#{stationName}, fault_type=#{faultType}, fault_level=#{faultLevel}, " +
            "fault_desc=#{faultDesc}, status=#{status}, longitude=#{longitude}, latitude=#{latitude} WHERE id=#{id}")
    int update(MaintenanceTask task);

    @Update("UPDATE maintenance_task SET status='DISPATCHED', assignee_id=#{assigneeId}, assignee_name=#{assigneeName} WHERE id=#{id}")
    int updateAssign(@Param("id") Long id, @Param("assigneeId") Long assigneeId, @Param("assigneeName") String assigneeName);

    @Delete("DELETE FROM maintenance_task WHERE id = #{id}")
    int deleteById(@Param("id") Long id);

    @Select("SELECT status as name, COUNT(*) as value FROM maintenance_task GROUP BY status")
    List<Map<String, Object>> countGroupByStatus();

    @Select("SELECT fault_level as level, COUNT(*) as count FROM maintenance_task GROUP BY fault_level ORDER BY fault_level")
    List<Map<String, Object>> countGroupByFaultLevel();

    @Select("SELECT station_name as stationName, COUNT(*) as taskCount FROM maintenance_task WHERE status IN ('PENDING','PROCESSING') GROUP BY station_name ORDER BY taskCount DESC LIMIT 10")
    List<Map<String, Object>> selectStationTaskRanking();

    @Select("SELECT DATE(create_time) as date, COUNT(*) as count FROM maintenance_task " +
            "WHERE create_time >= DATE_SUB(CURDATE(), INTERVAL 7 DAY) " +
            "GROUP BY DATE(create_time) ORDER BY date")
    List<Map<String, Object>> selectTaskTrend();
}
