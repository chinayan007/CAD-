 ;; 我是闫立民，功能本人开发，本职BIM 工程师，电话19805421115，给我口稳定双休月入一万+的饭吃（不加班），我能在三个月培养一批BIM高端人才。
(defun c:ReplaceWithBox ( / ent obj vmin vmax pt1 pt2 doc )
  ;; 获取当前文档对象
  (setq doc (vla-get-activedocument (vlax-get-acad-object)))
  
  ;; 选择一个3D实体
  (setq ent (car (entsel "\n请选择一个3D实体：")))
  (if ent
    (progn
      ;; 锁定文档以确保操作准确性
      (vla-startundomark doc)
      
      ;; 获取实体的 VLA 对象
      (setq obj (vlax-ename->vla-object ent))
      
      ;; 检查实体是否支持 GetBoundingBox 方法
      (if (and obj (vlax-method-applicable-p obj 'GetBoundingBox))
        (progn
          ;; 获取实体的最小和最大边界框
          (vla-getboundingbox obj 'vmin 'vmax)
          
          ;; 转换边界框坐标为列表（确保是三维坐标）
          (setq vmin (append (vlax-safearray->list vmin) '(0.0 0.0 0.0))
                vmax (append (vlax-safearray->list vmax) '(0.0 0.0 0.0))
                vmin (list (car vmin) (cadr vmin) (caddr vmin))  ; 确保只取前三个值
                vmax (list (car vmax) (cadr vmax) (caddr vmax)))
          
          ;; 定义边界框的两个对角点
          (setq pt1 vmin
                pt2 vmax)
          
          ;; 保存原始实体的图层信息
          (setq original-layer (vla-get-layer obj))
          
          ;; 删除原始实体
          (vla-delete obj)
          
          ;; 确保命令行状态干净
          (command)
          
          ;; 创建与原始实体位置完全吻合的长方体
          ;; 使用非正交模式确保精确坐标
          (command "_.BOX" "_non" pt1 "_non" pt2)
          
          ;; 将新长方体放到原始实体的图层
          (vla-put-layer (vlax-ename->vla-object (entlast)) original-layer)
          
          (princ (strcat "\n已创建原位贴合的最小包裹长方体。"
                        "\n边界框: " (vl-princ-to-string pt1) " 至 " (vl-princ-to-string pt2)))
        )
        (princ "\n选择的对象不支持边界框计算。")
      )
      
      ;; 结束文档锁定
      (vla-endundomark doc)
    )
    (princ "\n未选择任何对象。")
  )
  (princ)
)
