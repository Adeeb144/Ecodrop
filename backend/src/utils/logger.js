const fs = require('fs');
const path = require('path');

// Ensure logs directory exists
const logsDir = path.join(__dirname, '../../logs');
if (!fs.existsSync(logsDir)) {
  fs.mkdirSync(logsDir, { recursive: true });
}

/**
 * Simple logger utility
 * Logs to both console and file
 */
class Logger {
  constructor() {
    this.logFile = path.join(logsDir, 'ecodrop.log');
    this.logLevel = process.env.LOG_LEVEL || 'info';
    
    // Log levels with priorities
    this.levels = {
      error: 0,
      warn: 1,
      info: 2,
      debug: 3,
    };
  }

  /**
   * Check if message should be logged based on current log level
   */
  shouldLog(level) {
    return this.levels[level] <= this.levels[this.logLevel];
  }

  /**
   * Format log message
   */
  formatMessage(level, message, meta = {}) {
    const timestamp = new Date().toISOString();
    const pid = process.pid;
    
    let logMessage = `[${timestamp}] [${pid}] [${level.toUpperCase()}] ${message}`;
    
    if (Object.keys(meta).length > 0) {
      logMessage += ` ${JSON.stringify(meta)}`;
    }
    
    return logMessage;
  }

  /**
   * Write log to file
   */
  writeToFile(formattedMessage) {
    try {
      fs.appendFileSync(this.logFile, formattedMessage + '\n');
    } catch (error) {
      console.error('Failed to write to log file:', error);
    }
  }

  /**
   * Log message
   */
  log(level, message, meta = {}) {
    if (!this.shouldLog(level)) {
      return;
    }

    const formattedMessage = this.formatMessage(level, message, meta);
    
    // Console output with colors
    if (level === 'error') {
      console.error('\x1b[31m%s\x1b[0m', formattedMessage); // Red
    } else if (level === 'warn') {
      console.warn('\x1b[33m%s\x1b[0m', formattedMessage); // Yellow
    } else if (level === 'info') {
      console.info('\x1b[36m%s\x1b[0m', formattedMessage); // Cyan
    } else if (level === 'debug') {
      console.debug('\x1b[37m%s\x1b[0m', formattedMessage); // White
    }
    
    // Write to file (only in production or if LOG_FILE is set)
    if (process.env.NODE_ENV === 'production' || process.env.LOG_FILE) {
      this.writeToFile(formattedMessage);
    }
  }

  /**
   * Log error
   */
  error(message, meta = {}) {
    // Handle Error objects
    if (message instanceof Error) {
      meta.stack = message.stack;
      message = message.message;
    }
    this.log('error', message, meta);
  }

  /**
   * Log warning
   */
  warn(message, meta = {}) {
    this.log('warn', message, meta);
  }

  /**
   * Log info
   */
  info(message, meta = {}) {
    this.log('info', message, meta);
  }

  /**
   * Log debug
   */
  debug(message, meta = {}) {
    this.log('debug', message, meta);
  }

  /**
   * Log HTTP requests
   */
  http(req, res, responseTime) {
    const { method, url, ip } = req;
    const { statusCode } = res;
    const userAgent = req.get('User-Agent') || '';
    
    this.info(`${method} ${url}`, {
      statusCode,
      ip,
      userAgent,
      responseTime: `${responseTime}ms`,
    });
  }

  /**
   * Log API endpoint access
   */
  api(endpoint, userId, action, result = 'success') {
    this.info(`API: ${endpoint}`, {
      userId,
      action,
      result,
    });
  }

  /**
   * Log authentication events
   */
  auth(event, email, ip = '', result = 'success') {
    this.info(`Auth: ${event}`, {
      email,
      ip,
      result,
    });
  }

  /**
   * Log database operations
   */
  db(operation, collection, result = 'success', meta = {}) {
    this.info(`DB: ${operation} on ${collection}`, {
      result,
      ...meta,
    });
  }

  /**
   * Log security events
   */
  security(event, details = {}) {
    this.warn(`Security: ${event}`, details);
  }

  /**
   * Create child logger with additional context
   */
  child(context = {}) {
    const childLogger = Object.create(this);
    childLogger.defaultMeta = context;
    
    // Override log method to include default meta
    childLogger.log = (level, message, meta = {}) => {
      const combinedMeta = { ...this.defaultMeta, ...meta };
      this.log.call(this, level, message, combinedMeta);
    };
    
    return childLogger;
  }

  /**
   * Clear log file
   */
  clear() {
    try {
      fs.writeFileSync(this.logFile, '');
      this.info('Log file cleared');
    } catch (error) {
      this.error('Failed to clear log file', { error: error.message });
    }
  }

  /**
   * Get log file path
   */
  getLogFile() {
    return this.logFile;
  }

  /**
   * Get recent logs
   */
  getRecentLogs(lines = 100) {
    try {
      const data = fs.readFileSync(this.logFile, 'utf8');
      const logLines = data.split('\n').filter(line => line.trim());
      return logLines.slice(-lines);
    } catch (error) {
      this.error('Failed to read log file', { error: error.message });
      return [];
    }
  }
}

// Create singleton instance
const logger = new Logger();

module.exports = logger;