CREATE OR REPLACE FUNCTION brsmv07.sales_report(
    p_key  text,
    p_n    integer,
    p_base date DEFAULT DATE '2026-12-14',
    OUT operations bigint,
    OUT total      numeric
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_schema   text := lower(p_key);
    v_sql      text;
BEGIN
    IF p_key IS NULL OR p_key !~ '^[A-Za-z][A-Za-z0-9]{1,30}$' THEN
        RAISE EXCEPTION 'Некорректный Ключ_Студента: %', p_key;
    END IF;

    IF p_n IS NULL OR p_n < 0 THEN
        RAISE EXCEPTION 'N должен быть неотрицательным';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = v_schema) THEN
        RAISE EXCEPTION 'Схема % не найдена', v_schema;
    END IF;

    v_sql := format(
        'SELECT COUNT(*), COALESCE(SUM(s.quantity * i.price), 0)
           FROM %1$I.Sales s
           JOIN %1$I.Items i ON i.id = s.item_id
          WHERE s.sale_date BETWEEN %2$L::date - %3$s AND %2$L::date
            AND i.price > %3$s * 100
            AND i.keyword_tag LIKE %4$L',
        v_schema, p_base, p_n, '%' || p_key || '%'
    );

    EXECUTE v_sql INTO operations, total;
END;
$$;
