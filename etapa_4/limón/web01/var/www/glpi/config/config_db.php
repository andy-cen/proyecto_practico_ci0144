<?php
class DB extends DBmysql {
   public $dbhost = 'db.g04.ci0144.cr:3306';
   public $dbuser = 'glpi_app';
   public $dbpassword = 'REDACTED';
   public $dbdefault = 'glpi';
   public $use_utf8mb4 = true;
   public $allow_datetime = false;
   public $allow_signed_keys = false;
}
